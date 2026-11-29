using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Tests.Portfolios.Models;

/// <summary>
/// The client ledger must show on-chain wallet history while only counting it in the net metrics
/// when the wallet opted into investment treatment.
/// </summary>
public class PortfolioInfoTests
{
    private readonly PortfolioId _portfolioId = new(Guid.NewGuid());
    private readonly UserId _userId = new(Guid.NewGuid());
    private readonly BitcoinWalletId _walletId = new(Guid.NewGuid());
    private readonly DateTimeOffset _receivedAt = new(2025, 1, 1, 12, 0, 0, TimeSpan.Zero);
    private readonly DateTimeOffset _sentAt = new(2025, 1, 2, 12, 0, 0, TimeSpan.Zero);

    [Fact]
    public void GetPortfolioInfo_ShowsWalletTransactionsButExcludesThemFromMetricsWithoutFlag()
    {
        // Arrange
        var portfolio = CreatePortfolio(treatTransactionsAsInvestments: false);

        // Act
        var info = portfolio.GetPortfolioInfo();

        // Assert
        Assert.Equal(2, info.Transactions.Count);
        Assert.All(info.Transactions, transaction =>
            Assert.Equal(TransactionSourceType.Wallet, transaction.TransactionSource.Type));
        Assert.Equal(0m, info.NetBtc);
        Assert.Null(info.NetFiatAmount);
    }

    [Fact]
    public void GetPortfolioInfo_CountsWalletTransactionsInMetricsWithFlag()
    {
        // Arrange
        var portfolio = CreatePortfolio(treatTransactionsAsInvestments: true);

        // Act
        var info = portfolio.GetPortfolioInfo();

        // Assert
        Assert.Equal(2, info.Transactions.Count);
        Assert.Equal(0.3m, info.NetBtc);
        Assert.NotNull(info.NetFiatAmount);
        Assert.Equal(13_000m, info.NetFiatAmount!.Amount);
        Assert.Equal(FiatCurrency.UsDollar.Id, info.NetFiatAmount.FiatCurrency.Id);
    }

    [Fact]
    public void GetPortfolioInfo_IncludesManualAndWalletTransactionsInTheLedger()
    {
        // Arrange
        var manual = CreateManualTransaction(TransactionType.Buy, 0.4m, 20_000m);
        var portfolio = CreatePortfolio(
            treatTransactionsAsInvestments: false,
            manualTransactions: [manual]
        );

        // Act
        var info = portfolio.GetPortfolioInfo();

        // Assert
        Assert.Equal(3, info.Transactions.Count);
        Assert.Contains(info.Transactions, transaction => transaction.Id == manual.Id);
        Assert.Equal(0.4m, info.NetBtc);
        Assert.Equal(20_000m, info.NetFiatAmount!.Amount);
    }

    [Fact]
    public void GetPortfolioInfo_WhenManualTransfersExist_DoesNotCountThemAsHoldings()
    {
        // Manual Received/Sent rows are transfers, not acquisitions. The summary already ignores
        // them, so the ledger net must not inflate the holding either.
        var buy = CreateManualTransaction(TransactionType.Buy, 1m, 50_000m);
        var received = CreateManualTransaction(TransactionType.Received, 0.45m, 20_000m);
        var sent = CreateManualTransaction(TransactionType.Sent, 0.07m, 3_500m);
        var portfolio = CreatePortfolio(
            treatTransactionsAsInvestments: false,
            manualTransactions: [buy, received, sent]
        );

        // Act
        var info = portfolio.GetPortfolioInfo();

        // Assert
        Assert.Equal(5, info.Transactions.Count);
        Assert.Equal(1m, info.NetBtc);
        Assert.Equal(50_000m, info.NetFiatAmount!.Amount);
    }

    [Fact]
    public void GetPortfolioInfo_WhenWalletFlagOff_DoesNotCountWalletTransactionsOnTopOfManualBuys()
    {
        // Arrange: an exchange buy already represents the acquired bitcoin; the same coins are
        // imported through a connected wallet that did not opt into investment treatment.
        var manual = CreateManualTransaction(TransactionType.Buy, 0.5m, 25_000m);
        var portfolio = CreatePortfolio(
            treatTransactionsAsInvestments: false,
            manualTransactions: [manual]
        );

        // Act
        var info = portfolio.GetPortfolioInfo();

        // Assert: wallet rows are present for display, but the holding is the manual buy only.
        Assert.Equal(3, info.Transactions.Count);
        Assert.Equal(0.5m, info.NetBtc);
        Assert.Equal(25_000m, info.NetFiatAmount!.Amount);
    }

    [Fact]
    public void UpdateTransactionNote_OnBlockchainTransaction_StoresTheNoteWithoutChangingFinancials()
    {
        // Arrange
        var portfolio = CreatePortfolio(treatTransactionsAsInvestments: false);
        var transaction = portfolio.BitcoinWallets.Single().Transactions.First();

        // Act
        var result = portfolio.UpdateTransactionNote(transaction.TransactionId, "Bought at the top");

        // Assert
        Assert.True(result.IsSuccess);
        var updated = portfolio
            .BitcoinWallets
            .Single()
            .Transactions
            .Single(candidate => candidate.TransactionId == transaction.TransactionId);
        Assert.Equal("Bought at the top", updated.Note);
        Assert.Equal(transaction.BtcAmount.Amount, updated.BtcAmount.Amount);
        Assert.Equal(transaction.FiatAmountInUsd.Amount, updated.FiatAmountInUsd.Amount);
        Assert.Equal(transaction.TransactionHash, updated.TransactionHash);
    }

    [Fact]
    public void UpdateTransactionNote_OnUnknownTransaction_ReturnsFailure()
    {
        // Arrange
        var portfolio = CreatePortfolio(treatTransactionsAsInvestments: false);

        // Act
        var result = portfolio.UpdateTransactionNote(new TransactionId(Guid.NewGuid()), "note");

        // Assert
        Assert.False(result.IsSuccess);
        Assert.Single(result.Failures);
    }

    private Portfolio CreatePortfolio(
        bool treatTransactionsAsInvestments,
        IReadOnlyCollection<Transaction>? manualTransactions = null
    )
    {
        var wallet = new BitcoinWallet(
            _walletId,
            _portfolioId,
            new BitcoinAddresses([new BitcoinAddress("1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa")]),
            new WalletName("Wallet"),
            BlockchainNetwork.BitcoinMainnet,
            _receivedAt,
            new BitcoinAmount(0.3m),
            [
                CreateBlockchainTransaction(
                    TransactionType.Received,
                    0.5m,
                    fiatValue: 25_000m,
                    marketPrice: 50_000m,
                    timestamp: _receivedAt
                ),
                CreateBlockchainTransaction(
                    TransactionType.Sent,
                    0.2m,
                    fiatValue: 12_000m,
                    marketPrice: 60_000m,
                    timestamp: _sentAt
                )
            ],
            treatTransactionsAsInvestments: treatTransactionsAsInvestments
        );

        return new Portfolio(
            _portfolioId,
            new ManualTransactions(manualTransactions ?? []),
            _userId,
            displayCurrency: FiatCurrency.UsDollar,
            bitcoinWallets: new BitcoinWallets([wallet])
        );
    }

    private Transaction CreateManualTransaction(
        TransactionType type,
        decimal btcAmount,
        decimal fiatAmount
    ) => new(
        _portfolioId,
        new TransactionId(Guid.NewGuid()),
        type,
        new FiatAmount(fiatAmount, FiatCurrency.UsDollar),
        new BitcoinAmount(btcAmount),
        _receivedAt.AddDays(-3),
        new FiatAmount(fiatAmount / btcAmount, FiatCurrency.UsDollar),
        TransactionSource.Unknown,
        new FiatAmount(fiatAmount, FiatCurrency.UsDollar)
    );

    private BlockchainTransaction CreateBlockchainTransaction(
        TransactionType type,
        decimal btcAmount,
        decimal fiatValue,
        decimal marketPrice,
        DateTimeOffset timestamp
    ) => new(
        TransactionHash: new TransactionHash(Guid.NewGuid().ToString("N")),
        Status: BlockchainTransactionStatus.Confirmed,
        FromAddress: new BitcoinAddress("1BoatSLRHtKNngkdXEeobR76b53LETtpyT"),
        ToAddress: new BitcoinAddress("1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa"),
        FiatFee: FiatAmount.ZeroUsDollars,
        BitcoinWalletId: _walletId,
        PortfolioId: _portfolioId,
        TransactionId: new TransactionId(Guid.NewGuid()),
        Type: type,
        FiatAmountInUsd: new FiatAmount(fiatValue, FiatCurrency.UsDollar),
        BtcAmount: new BitcoinAmount(btcAmount),
        Timestamp: timestamp,
        MarketPriceInUsd: new FiatAmount(marketPrice, FiatCurrency.UsDollar),
        TransactionSource: TransactionSource.FromWallet(_walletId, "Wallet"),
        FiatAmountInDisplayCurrency: new FiatAmount(fiatValue, FiatCurrency.UsDollar)
    );
}
