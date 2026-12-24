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

    [Fact]
    public void Adapt_ReportsTheBrandMarkAfterACustomAvatarReplacesIt()
    {
        // A branded wallet keeps its mark even after the avatar is customised.
        var wallet = BitcoinWallet
            .Create(
                new PortfolioId(Guid.NewGuid()),
                BitcoinAddresses.From([AddressA]),
                new WalletName("Wallet"),
                new WalletAvatar(new WalletIcon("brand:ledger"), new WalletColor("#FF1A237E"))
            )
            .WithIdentity(
                new WalletName("Wallet"),
                new WalletAvatar(new WalletIcon("3"), new WalletColor("#FF1B5E20"))
            );

        var dto = wallet.Adapt<BitcoinWalletDto>();

        Assert.Equal("3", dto.Icon);
        Assert.Equal("brand:ledger", dto.Brand);
    }

    [Fact]
    public void Adapt_OmitsTheBrandForAWalletWithoutABrandMark()
    {
        var wallet = BitcoinWallet.Create(
            new PortfolioId(Guid.NewGuid()),
            BitcoinAddresses.From([AddressA]),
            new WalletName("Wallet"),
            new WalletAvatar(new WalletIcon("3"), new WalletColor("#FF1A237E"))
        );

        var dto = wallet.Adapt<BitcoinWalletDto>();

        Assert.Equal("3", dto.Icon);
        Assert.Null(dto.Brand);
    }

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

    [Fact]
    public void Adapt_ExposesTheDerivedSyncStatus()
    {
        var wallet = BitcoinWallet.Create(
            new PortfolioId(Guid.NewGuid()),
            BitcoinAddresses.From([AddressA]),
            new WalletName("Wallet")
        );

        Assert.Equal(
            BitcoinWalletSyncStatus.Syncing,
            wallet.Adapt<BitcoinWalletDto>().SyncStatus
        );
        var failed = wallet
            .WithSyncFailure(
                DateTimeOffset.UtcNow,
                BitcoinWalletSyncFailureCodes.InvalidAddress
            )
            .Adapt<BitcoinWalletDto>();
        Assert.Equal(BitcoinWalletSyncStatus.Failed, failed.SyncStatus);
        Assert.Equal(BitcoinWalletSyncFailureCodes.InvalidAddress, failed.SyncFailureCode);

        var pending = wallet
            .WithSyncFailure(
                DateTimeOffset.UtcNow.AddSeconds(-5),
                BitcoinWalletSyncFailureCodes.ProviderError
            )
            .WithSyncRequested(DateTimeOffset.UtcNow)
            .Adapt<BitcoinWalletDto>();
        Assert.Equal(BitcoinWalletSyncStatus.Syncing, pending.SyncStatus);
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
