using Hodler.Domain.Portfolios.Models.BitcoinWallets;

namespace Hodler.Domain.Tests.Portfolios.Models;

public class WalletIconTests
{
    [Theory]
    [InlineData("0")]
    [InlineData("9")]
    [InlineData("25")]
    [InlineData("\u20BF")]
    [InlineData("💎")]
    [InlineData("brand:bitbox")]
    [InlineData("brand:coldcard")]
    [InlineData("brand:ledger")]
    [InlineData("brand:trezor")]
    [InlineData("brand:keystone")]
    [InlineData("brand:liana")]
    [InlineData("brand:some-wallet_2")]
    public void Constructor_AcceptsClientAvatarCodes(string value)
    {
        var icon = new WalletIcon(value);

        Assert.Equal(value, icon.Value);
    }

    [Fact]
    public void Constructor_TrimsSurroundingWhitespace()
    {
        var icon = new WalletIcon("  brand:bitbox  ");

        Assert.Equal("brand:bitbox", icon.Value);
    }

    [Theory]
    [InlineData("")]
    [InlineData("   ")]
    [InlineData("not-an-icon")]
    [InlineData("brand:")]
    [InlineData("brand:not a slug")]
    [InlineData("brand:bad/slug")]
    [InlineData("💎💎")]
    [InlineData("1234")]
    public void Constructor_RejectsUnknownCodes(string value)
    {
        Assert.Throws<ArgumentException>(() => new WalletIcon(value));
    }

    [Fact]
    public void Constructor_RejectsOverlongCodes()
    {
        var tooLong = "brand:" + new string('a', 60);

        Assert.Throws<ArgumentException>(() => new WalletIcon(tooLong));
    }
}
