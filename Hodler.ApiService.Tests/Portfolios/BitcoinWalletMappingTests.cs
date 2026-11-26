using Hodler.ApiService.Mappings.Portfolios;
using Hodler.Contracts.Portfolios.Wallets;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;
using Mapster;

namespace Hodler.ApiService.Tests.Portfolios;

public class BitcoinWalletMappingTests
{
    private const string AddressA = "1BoatSLRHtKNngkdXEeobR76b53LETtpyT";
    private const string AddressB = "1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa";

    // The transaction DTO mapping calls Adapt<FiatAmountDto>() inside its expression, which
    // resolves against the global config exactly like the running API does.
    static BitcoinWalletMappingTests() =>
        TypeAdapterConfig.GlobalSettings.Scan(typeof(BitcoinWalletMapping).Assembly);

    [Fact]
    public void Adapt_ExposesPrimaryAndAllWalletAddresses()
    {
        var wallet = BitcoinWallet.Create(
            new PortfolioId(Guid.NewGuid()),
            BitcoinAddresses.From([AddressA, AddressB]),
            new WalletName("Wallet")
        );

        var dto = wallet.Adapt<BitcoinWalletDto>();

        Assert.Equal([AddressA, AddressB], dto.Addresses);
        Assert.Equal(0, dto.TotalTransactionCount);
    }

    [Fact]
    public void Adapt_WithManyTransactions_CapsThePayloadAndReportsTheTotal()
    {
        const int transactionCount = BitcoinWalletMapping.MaxTransactionsInResponse + 50;
        var walletId = new BitcoinWalletId(Guid.NewGuid());
        var portfolioId = new PortfolioId(Guid.NewGuid());
        var wallet = new BitcoinWallet(
            walletId,
            portfolioId,
            BitcoinAddresses.From([AddressA]),
            new WalletName("Wallet"),
            BlockchainNetwork.BitcoinMainnet,
            DateTimeOffset.UtcNow,
            BitcoinAmount.Zero,
            Enumerable
                .Range(0, transactionCount)
                .Select(index => CreateTransaction(portfolioId, walletId, index))
                .ToList()
        );

        var dto = wallet.Adapt<BitcoinWalletDto>();

        Assert.Equal(BitcoinWalletMapping.MaxTransactionsInResponse, dto.Transactions.Count);
        Assert.Equal(transactionCount, dto.TotalTransactionCount);

        var timestamps = dto.Transactions.Select(transaction => transaction.Timestamp).ToList();
        Assert.Equal(timestamps.OrderByDescending(timestamp => timestamp), timestamps);
    }

    private static BlockchainTransaction CreateTransaction(
        PortfolioId portfolioId,
        BitcoinWalletId walletId,
        int index
    ) =>
        new(
            TransactionHash: new TransactionHash(Guid.NewGuid().ToString("N")),
            Status: BlockchainTransactionStatus.Confirmed,
            FromAddress: new BitcoinAddress(AddressB),
            ToAddress: new BitcoinAddress(AddressA),
            FiatFee: FiatAmount.ZeroUsDollars,
            BitcoinWalletId: walletId,
            PortfolioId: portfolioId,
            TransactionId: new TransactionId(Guid.NewGuid()),
            Type: TransactionType.Received,
            FiatAmountInUsd: new FiatAmount(1m, FiatCurrency.UsDollar),
            BtcAmount: new BitcoinAmount(0.0001m),
            Timestamp: new DateTimeOffset(2025, 1, 1, 12, 0, 0, TimeSpan.Zero).AddMinutes(index),
            MarketPriceInUsd: new FiatAmount(50_000m, FiatCurrency.UsDollar),
            TransactionSource: TransactionSource.FromWallet(walletId, "Wallet"),
            FiatAmountInDisplayCurrency: new FiatAmount(1m, FiatCurrency.UsDollar)
        );
}
