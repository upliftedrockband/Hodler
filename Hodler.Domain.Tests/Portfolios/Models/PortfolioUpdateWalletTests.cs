using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;

namespace Hodler.Domain.Tests.Portfolios.Models;

public class PortfolioUpdateWalletTests
{
    private readonly PortfolioId _portfolioId = new(Guid.NewGuid());
    private readonly UserId _userId = new(Guid.NewGuid());
    private readonly BitcoinWalletId _walletId = new(Guid.NewGuid());
    private readonly DateTimeOffset _connectedAt = new(2025, 1, 1, 12, 0, 0, TimeSpan.Zero);

    [Fact]
    public void UpdateBitcoinWallet_RenamesTheWalletAndReplacesItsAvatar()
    {
        // Arrange
        var portfolio = CreatePortfolio();

        // Act
        var result = portfolio.UpdateBitcoinWallet(
            _walletId,
            new WalletName("Cold storage"),
            new WalletAvatar(new WalletIcon("brand:coldcard"), new WalletColor("#FFB71C1C"))
        );

        // Assert
        Assert.True(result.IsSuccess);
        var wallet = Assert.Single(portfolio.BitcoinWallets);
        Assert.Equal("Cold storage", wallet.WalletName.Value);
        Assert.Equal("brand:coldcard", wallet.Avatar.Icon.Value);
        Assert.Equal("#FFB71C1C", wallet.Avatar.Color.Value);
        // The rename is presentational: history, balance and the investment flag stay.
        Assert.Equal(0.3m, wallet.Balance.Amount);
        Assert.Single(wallet.Transactions);
        Assert.True(wallet.TreatTransactionsAsInvestments);
        Assert.Equal(_walletId, wallet.Id);
    }

    [Fact]
    public void UpdateBitcoinWallet_KeepsTheBrandMarkWhenACustomAvatarReplacesIt()
    {
        // Arrange: a Ledger wallet connected with its own brand mark.
        var portfolio = CreatePortfolio(new WalletIcon("brand:ledger"));

        // Act: the user switches to a custom icon.
        var result = portfolio.UpdateBitcoinWallet(
            _walletId,
            new WalletName("Wallet"),
            new WalletAvatar(new WalletIcon("3"), new WalletColor("#FF1B5E20"))
        );

        // Assert: the avatar changed, the brand is still available for the picker.
        Assert.True(result.IsSuccess);
        var wallet = Assert.Single(portfolio.BitcoinWallets);
        Assert.Equal("3", wallet.Avatar.Icon.Value);
        Assert.Equal("brand:ledger", wallet.Brand?.Value);
    }

    [Fact]
    public void Create_CapturesTheBrandMarkFromTheConnectAvatar()
    {
        // Arrange / Act
        var wallet = BitcoinWallet.Create(
            _portfolioId,
            new BitcoinAddresses([new BitcoinAddress("1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa")]),
            new WalletName("Trezor Wallet"),
            new WalletAvatar(new WalletIcon("brand:trezor"), new WalletColor("#FF1A237E"))
        );

        // Assert
        Assert.Equal("brand:trezor", wallet.Brand?.Value);
    }

    [Fact]
    public void Create_CapturesTheBrandEvenWhenTheConnectAvatarIsCustom()
    {
        // Act: a Ledger wallet connected with the user's own icon from the start.
        var wallet = BitcoinWallet.Create(
            _portfolioId,
            new BitcoinAddresses([new BitcoinAddress("1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa")]),
            new WalletName("Ledger"),
            new WalletAvatar(new WalletIcon("3"), new WalletColor("#FF1A237E")),
            brand: new WalletIcon("brand:ledger")
        );

        // Assert: the picker can still offer "Use wallet logo".
        Assert.Equal("3", wallet.Avatar.Icon.Value);
        Assert.Equal("brand:ledger", wallet.Brand?.Value);
    }

    [Fact]
    public void Create_RejectsABrandThatIsNotABrandCode()
    {
        Assert.Throws<ArgumentException>(() =>
            BitcoinWallet.Create(
                _portfolioId,
                new BitcoinAddresses([new BitcoinAddress("1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa")]),
                new WalletName("Wallet"),
                new WalletAvatar(new WalletIcon("3"), new WalletColor("#FF1A237E")),
                brand: new WalletIcon("3")
            )
        );
    }

    [Fact]
    public void Create_DoesNotInventABrandForAManualWallet()
    {
        // Act
        var wallet = BitcoinWallet.Create(
            _portfolioId,
            new BitcoinAddresses([new BitcoinAddress("1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa")]),
            new WalletName("Manual"),
            new WalletAvatar(new WalletIcon("3"), new WalletColor("#FF1A237E"))
        );

        // Assert
        Assert.Null(wallet.Brand);
    }

    [Fact]
    public void UpdateBitcoinWallet_WhenTheWalletIsNotConnected_ReturnsFailure()
    {
        // Arrange
        var portfolio = CreatePortfolio();

        // Act
        var result = portfolio.UpdateBitcoinWallet(
            new BitcoinWalletId(Guid.NewGuid()),
            new WalletName("Cold storage"),
            new WalletAvatar()
        );

        // Assert
        Assert.False(result.IsSuccess);
        Assert.Equal("Wallet", Assert.Single(portfolio.BitcoinWallets).WalletName.Value);
    }

    [Fact]
    public void GetPortfolioInfo_LabelsWalletTransactionsWithTheCurrentWalletName()
    {
        // Arrange
        var portfolio = CreatePortfolio();

        // Act
        portfolio.UpdateBitcoinWallet(
            _walletId,
            new WalletName("Cold storage"),
            new WalletAvatar()
        );
        var info = portfolio.GetPortfolioInfo();

        // Assert
        var transaction = Assert.Single(info.Transactions);
        Assert.Equal("Cold storage", transaction.TransactionSource.Name);
        Assert.Equal(_walletId.Value.ToString(), transaction.TransactionSource.Identifier);
    }

    private Portfolio CreatePortfolio(WalletIcon? avatarIcon = null)
    {
        var wallet = new BitcoinWallet(
            _walletId,
            _portfolioId,
            new BitcoinAddresses([new BitcoinAddress("1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa")]),
            new WalletName("Wallet"),
            BlockchainNetwork.BitcoinMainnet,
            _connectedAt,
            new BitcoinAmount(0.3m),
            [CreateBlockchainTransaction()],
            avatar: avatarIcon == null
                ? null
                : new WalletAvatar(avatarIcon, new WalletColor("#FF1A237E")),
            treatTransactionsAsInvestments: true,
            brand: avatarIcon
        );

        return new Portfolio(
            _portfolioId,
            new ManualTransactions([]),
            _userId,
            bitcoinWallets: new BitcoinWallets([wallet])
        );
    }

    private BlockchainTransaction CreateBlockchainTransaction() =>
        new(
            TransactionHash: new TransactionHash(Guid.NewGuid().ToString("N")),
            Status: BlockchainTransactionStatus.Confirmed,
            FromAddress: new BitcoinAddress("1BoatSLRHtKNngkdXEeobR76b53LETtpyT"),
            ToAddress: new BitcoinAddress("1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa"),
            FiatFee: FiatAmount.ZeroUsDollars,
            BitcoinWalletId: _walletId,
            PortfolioId: _portfolioId,
            TransactionId: new TransactionId(Guid.NewGuid()),
            Type: TransactionType.Received,
            FiatAmountInUsd: new FiatAmount(15_000m, FiatCurrency.UsDollar),
            BtcAmount: new BitcoinAmount(0.3m),
            Timestamp: _connectedAt,
            MarketPriceInUsd: new FiatAmount(50_000m, FiatCurrency.UsDollar),
            TransactionSource: TransactionSource.FromWallet(_walletId, "Wallet"),
            FiatAmountInDisplayCurrency: new FiatAmount(15_000m, FiatCurrency.UsDollar)
        );
}
