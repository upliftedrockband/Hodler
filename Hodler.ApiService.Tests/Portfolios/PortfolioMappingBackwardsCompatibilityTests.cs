using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;
using Hodler.Integration.Repositories.Portfolios.Entities;
using Hodler.Integration.Repositories.Portfolios.Mappings;
using Mapster;
using BitcoinWallet = Hodler.Integration.Repositories.Portfolios.Entities.BitcoinWallet;
using BlockchainTransaction = Hodler.Integration.Repositories.Portfolios.Entities.BlockchainTransaction;
using PortfolioEntity = Hodler.Integration.Repositories.Portfolios.Entities.Portfolio;

namespace Hodler.ApiService.Tests.Portfolios;

/// <summary>
/// Guards backwards compatibility for portfolios stored before the investment fields existed:
/// the blockchain transaction rows have no display amount, no source columns, and the
/// <see cref="BlockchainTransaction.Portfolio"/> navigation is not loaded.
/// </summary>
public class PortfolioMappingBackwardsCompatibilityTests
{
    private readonly Guid _portfolioId = Guid.NewGuid();
    private readonly Guid _walletId = Guid.NewGuid();

    [Fact]
    public void Adapt_LegacyBlockchainTransactionWithoutDisplayAmount_DoesNotThrowAndFallsBackToStoredValue()
    {
        // Arrange
        var config = CreateConfig();
        var portfolio = CreatePortfolioEntity(FiatCurrency.Euro, legacyTransaction: true);

        // Act
        var adapted = portfolio.Adapt<Hodler.Domain.Portfolios.Models.IPortfolio>(config);

        // Assert
        var wallet = Assert.Single(adapted.BitcoinWallets);
        var transaction = Assert.Single(wallet.Transactions);

        Assert.Equal(25_000m, transaction.FiatAmountInDisplayCurrency.Amount);
        Assert.Equal(FiatCurrency.Euro.Id, transaction.FiatAmountInDisplayCurrency.FiatCurrency.Id);
        Assert.Equal(25_000m, transaction.FiatAmountInUsd.Amount);
        Assert.Equal(FiatCurrency.UsDollar.Id, transaction.FiatAmountInUsd.FiatCurrency.Id);

        // Legacy rows have no source columns: derive it from the owning wallet instead of throwing.
        Assert.Equal(TransactionSourceType.Wallet, transaction.TransactionSource.Type);
        Assert.Equal("Wallet", transaction.TransactionSource.Name);
    }

    [Fact]
    public void Adapt_WalletWithAddressArray_MapsEveryAddress()
    {
        // Arrange
        var config = CreateConfig();
        var portfolio = CreatePortfolioEntity(FiatCurrency.UsDollar, legacyTransaction: false);

        // Act
        var adapted = portfolio.Adapt<Hodler.Domain.Portfolios.Models.IPortfolio>(config);

        // Assert
        var wallet = Assert.Single(adapted.BitcoinWallets);
        Assert.Equal(
            ["1BoatSLRHtKNngkdXEeobR76b53LETtpyT", "1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa"],
            wallet.Addresses.Select(address => address.Value)
        );
    }

    [Fact]
    public void Adapt_BlockchainTransactionWithoutLoadedPortfolioNavigation_DoesNotThrow()
    {
        // Arrange
        var config = CreateConfig();
        var portfolio = CreatePortfolioEntity(FiatCurrency.UsDollar, legacyTransaction: false);
        var transaction = portfolio.BitcoinWallets.Single().BlockchainTransactions.Single();
        Assert.Null(transaction.Portfolio);

        // Act
        var adapted = portfolio.Adapt<Hodler.Domain.Portfolios.Models.IPortfolio>(config);

        // Assert
        Assert.Equal(
            18_000m,
            adapted.BitcoinWallets.Single().Transactions.Single().FiatAmountInDisplayCurrency.Amount
        );
    }

    [Fact]
    public void Adapt_BlockchainTransactionWithStoredSourceColumns_PreservesThem()
    {
        // Arrange
        var config = CreateConfig();
        var portfolio = CreatePortfolioEntity(FiatCurrency.UsDollar, legacyTransaction: false);
        var transaction = portfolio.BitcoinWallets.Single().BlockchainTransactions.Single();
        transaction.SourceType = (int)TransactionSourceType.Wallet;
        transaction.SourceIdentifier = _walletId.ToString();
        transaction.SourceName = "Cold storage";

        // Act
        var adapted = portfolio.Adapt<Hodler.Domain.Portfolios.Models.IPortfolio>(config);

        // Assert
        var adaptedTransaction = adapted.BitcoinWallets.Single().Transactions.Single();
        Assert.Equal("Cold storage", adaptedTransaction.TransactionSource.Name);
        Assert.Equal(_walletId.ToString(), adaptedTransaction.TransactionSource.Identifier);
    }

    [Fact]
    public void Adapt_BlockchainTransactionWithoutTransactionId_DerivesAStableIdFromTheHash()
    {
        // Arrange
        var config = CreateConfig();
        var portfolio = CreatePortfolioEntity(FiatCurrency.UsDollar, legacyTransaction: false);
        portfolio.BitcoinWallets.Single().BlockchainTransactions.Single().TransactionId = Guid.Empty;

        // Act
        var first = portfolio.Adapt<Hodler.Domain.Portfolios.Models.IPortfolio>(config);
        var second = portfolio.Adapt<Hodler.Domain.Portfolios.Models.IPortfolio>(config);

        // Assert
        var firstId = first.BitcoinWallets.Single().Transactions.Single().TransactionId;
        var secondId = second.BitcoinWallets.Single().Transactions.Single().TransactionId;
        Assert.NotEqual(Guid.Empty, firstId.Value);
        Assert.Equal(firstId.Value, secondId.Value);
    }

    [Fact]
    public void Adapt_WatchOnlyWallet_RoundTripsTheDescriptor()
    {
        // Arrange
        const string descriptor =
            "wpkh([73c5da0a/84'/0'/0']xpub6CatWdiZiodmUeTDp8LT5or8nmbKNcuyvz7WyksVFkKB4RHwCD3XyuvPEbvqAQY3rAPshWcMLoP2fMFMKHPJ4ZeZXYVUhLv1VMrjPC7PW6V/<0;1>/*)";
        var config = CreateConfig();
        var portfolio = CreatePortfolioEntity(FiatCurrency.UsDollar, legacyTransaction: false);
        portfolio.BitcoinWallets.Single().Descriptor = descriptor;

        // Act
        var adapted = portfolio.Adapt<Hodler.Domain.Portfolios.Models.IPortfolio>(config);

        // Assert
        var wallet = Assert.Single(adapted.BitcoinWallets);
        Assert.NotNull(wallet.Descriptor);
        Assert.Equal(descriptor, wallet.Descriptor!.Value);
        Assert.Equal(
            "bc1qcr8te4kr609gcawutmrza0j4xv80jy8z306fyu",
            wallet.Descriptor.PrimaryAddress
        );

        var roundTripped = wallet.Adapt<BitcoinWallet>(config);
        Assert.Equal(descriptor, roundTripped.Descriptor);
    }

    [Fact]
    public void Adapt_Wallet_PreservesTheTreatTransactionsAsInvestmentsFlag()
    {
        // Arrange
        var config = CreateConfig();
        var portfolio = CreatePortfolioEntity(FiatCurrency.UsDollar, legacyTransaction: false);
        portfolio.BitcoinWallets.Single().TreatTransactionsAsInvestments = false;

        // Act
        var adapted = portfolio.Adapt<Hodler.Domain.Portfolios.Models.IPortfolio>(config);

        // Assert
        Assert.False(adapted.BitcoinWallets.Single().TreatTransactionsAsInvestments);
    }

    [Fact]
    public void Adapt_Wallet_RoundTripsTheSyncFailureFields()
    {
        // Arrange
        var config = CreateConfig();
        var portfolio = CreatePortfolioEntity(FiatCurrency.UsDollar, legacyTransaction: false);
        var failedAt = new DateTimeOffset(2026, 12, 22, 12, 0, 0, TimeSpan.Zero);
        var wallet = portfolio.BitcoinWallets.Single();
        wallet.LastSyncFailedAt = failedAt;
        wallet.LastSyncFailureCode = BitcoinWalletSyncFailureCodes.ProviderError;

        // Act
        var adapted = portfolio.Adapt<Hodler.Domain.Portfolios.Models.IPortfolio>(config);

        // Assert
        var adaptedWallet = Assert.Single(adapted.BitcoinWallets);
        Assert.Equal(BitcoinWalletSyncStatus.Failed, adaptedWallet.SyncStatus);
        Assert.Equal(failedAt, adaptedWallet.LastSyncFailedAt);
        Assert.Equal(
            BitcoinWalletSyncFailureCodes.ProviderError,
            adaptedWallet.LastSyncFailureCode
        );

        var roundTripped = adaptedWallet.Adapt<BitcoinWallet>(config);
        Assert.Equal(failedAt, roundTripped.LastSyncFailedAt);
        Assert.Equal(BitcoinWalletSyncFailureCodes.ProviderError, roundTripped.LastSyncFailureCode);
    }

    private static TypeAdapterConfig CreateConfig()
    {
        var config = new TypeAdapterConfig();
        new PortfolioMapping().Register(config);
        return config;
    }

    private PortfolioEntity CreatePortfolioEntity(FiatCurrency displayCurrency, bool legacyTransaction)
    {
        var transaction = new BlockchainTransaction
        {
            PortfolioId = _portfolioId,
            BitcoinWalletId = _walletId,
            TransactionHash = Guid.NewGuid().ToString("N"),
            BtcAmount = 0.5m,
            MarketPriceInUsd = 50_000m,
            FiatValueInUsd = 25_000m,
            Timestamp = new DateTimeOffset(2025, 1, 1, 12, 0, 0, TimeSpan.Zero),
            Status = (int)BlockchainTransactionStatus.Confirmed,
            FromAddress = "1BoatSLRHtKNngkdXEeobR76b53LETtpyT",
            ToAddress = "1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa",
            NetworkFeeInBtc = 0.0001m,
            NetworkFeeInUsd = 5m,
            Type = (int)TransactionType.Received,
            TransactionId = Guid.NewGuid(),
            FiatAmountInDisplayCurrency = legacyTransaction ? null : 18_000m,
            SourceType = legacyTransaction ? null : (int)TransactionSourceType.Wallet,
            SourceIdentifier = legacyTransaction ? null : _walletId.ToString(),
            SourceName = legacyTransaction ? null : "Wallet"
        };

        var wallet = new BitcoinWallet
        {
            BitcoinWalletId = _walletId,
            PortfolioId = _portfolioId,
            Addresses =
            [
                "1BoatSLRHtKNngkdXEeobR76b53LETtpyT",
                "1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa",
            ],
            WalletName = "Wallet",
            Network = 1,
            ConnectedDate = new DateTimeOffset(2025, 1, 1, 12, 0, 0, TimeSpan.Zero),
            Balance = 0.5m,
            AvatarIcon = "0",
            AvatarColor = "#2E1065",
            TreatTransactionsAsInvestments = true,
            BlockchainTransactions = [transaction]
        };

        return new PortfolioEntity
        {
            PortfolioId = _portfolioId,
            UserId = Guid.NewGuid().ToString(),
            DisplayCurrency = displayCurrency.Id,
            TaxExemptionMinimumHoldingPeriod = 1,
            BitcoinWallets = [wallet]
        };
    }
}
