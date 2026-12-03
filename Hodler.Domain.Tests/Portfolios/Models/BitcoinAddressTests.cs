using Hodler.Domain.Portfolios.Models.BitcoinWallets;

namespace Hodler.Domain.Tests.Portfolios.Models;

public class BitcoinAddressTests
{
    [Theory]
    [InlineData("1BoatSLRHtKNngkdXEeobR76b53LETtpyT")] // Legacy P2PKH
    [InlineData("3J98t1WpEZ73CNmQviecrnyiWrnqRhWNLy")] // Nested SegWit P2SH
    [InlineData("bc1qar0srrr7xfkvy5l643lydnw9re59gtzzwf5mdq")] // Native SegWit P2WPKH
    [InlineData("bc1qrp33g0q5c5txsp9arysrx4k6zdkfs4nce4xj0gdcccefvpysxf3qccfmv3")] // P2WSH
    [InlineData("bc1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vqzk5jj0")] // Taproot P2TR
    public void Constructor_AcceptsEveryMainnetAddressType(string address)
    {
        var parsed = new BitcoinAddress(address);

        Assert.Equal(address, parsed.Value);
    }

    [Theory]
    [InlineData(
        "BC1QAR0SRRR7XFKVY5L643LYDNW9RE59GTZZWF5MDQ",
        "bc1qar0srrr7xfkvy5l643lydnw9re59gtzzwf5mdq"
    )]
    [InlineData(
        "BC1P0XLXVLHEMJA6C4DQV22UAPCTQUPFHLXM9H8Z3K2E72Q4K9HCZ7VQZK5JJ0",
        "bc1p0xlxvlhemja6c4dqv22uapctqupfhlxm9h8z3k2e72q4k9hcz7vqzk5jj0"
    )]
    // Sample from the bug report; Bech32 itself is case-insensitive.
    [InlineData(
        "bc1p5d7rjq7g6rdk2yhzks9smlqtedJ4g2mS22s32t2",
        "bc1p5d7rjq7g6rdk2yhzks9smlqtedj4g2ms22s32t2"
    )]
    public void Constructor_NormalizesCaseInsensitiveBech32ToLowercase(
        string address,
        string expected
    )
    {
        var parsed = new BitcoinAddress(address);

        Assert.Equal(expected, parsed.Value);
    }

    [Fact]
    public void Constructor_TrimsSurroundingWhitespace()
    {
        var parsed = new BitcoinAddress("  bc1qar0srrr7xfkvy5l643lydnw9re59gtzzwf5mdq\n");

        Assert.Equal("bc1qar0srrr7xfkvy5l643lydnw9re59gtzzwf5mdq", parsed.Value);
    }

    [Fact]
    public void Constructor_KeepsBase58AddressesCaseSensitive()
    {
        // Lowercasing a Base58 address would change which key it pays.
        var parsed = new BitcoinAddress("3J98t1WpEZ73CNmQviecrnyiWrnqRhWNLy");

        Assert.Equal("3J98t1WpEZ73CNmQviecrnyiWrnqRhWNLy", parsed.Value);
    }

    [Theory]
    [InlineData("not-an-address")]
    [InlineData("tb1qar0srrr7xfkvy5l643lydnw9re59gtzzwf5mdq")] // Testnet
    [InlineData("bc1")]
    public void Constructor_RejectsInvalidAddresses(string address)
    {
        Assert.Throws<ArgumentException>(() => new BitcoinAddress(address));
    }

    [Theory]
    [InlineData("")]
    [InlineData("   ")]
    public void Constructor_RejectsEmptyAddresses(string address)
    {
        Assert.Throws<ArgumentException>(() => new BitcoinAddress(address));
    }
}
