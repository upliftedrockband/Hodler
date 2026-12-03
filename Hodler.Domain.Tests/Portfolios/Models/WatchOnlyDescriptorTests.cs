using Hodler.Domain.Portfolios.Models.BitcoinWallets;

namespace Hodler.Domain.Tests.Portfolios.Models;

public class WatchOnlyDescriptorTests
{
    private const string Fingerprint = "73c5da0a";
    private const string Xpub =
        "xpub6CatWdiZiodmUeTDp8LT5or8nmbKNcuyvz7WyksVFkKB4RHwCD3XyuvPEbvqAQY3rAPshWcMLoP2fMFMKHPJ4ZeZXYVUhLv1VMrjPC7PW6V";
    private const string AccountDescriptor = $"wpkh([{Fingerprint}/84'/0'/0']{Xpub}/<0;1>/*)";

    private const string FirstReceiveAddress = "bc1qcr8te4kr609gcawutmrza0j4xv80jy8z306fyu";
    private const string SecondReceiveAddress = "bc1qnjg0jd8228aq7egyzacy8cys3knf9xvrerkf9g";
    private const string FirstChangeAddress = "bc1q8c6fshw2dlwun7ekn9qwf37cu2rn755upcp6el";

    private const string Zpub =
        "zpub6rFR7y4Q2AijBEqTUquhVz398htDFrtymD9xYYfG1m4wAcvPhXNfE3EfH1r1ADqtfSdVCToUG868RvUUkgDKf31mGDtKsAYz2oz2AGutZYs";
    private const string Ypub =
        "ypub6XR9pJPUsVBFKweLeV85HtwdxjjmKEuUr6djm9mNdkh47X7ASsD6byaXFotRAKByFoWgSzCuoTjaYdrv2yoJroLAPtBuHFjVm5vNmhyNehE";

    private const string UserDescriptor =
        "wpkh([c576ac8b/84'/0'/0']xpub6CmVKLQ79uZ24oUy5XU5shEzbEJha8LxC5nvDWMpau8VACGuE8ZHi9J7QbMh7RELodFZiXGPzwwuY4uiVPtnALmyHKVKk7VQzHXYHzBiRcV/<0;1>/*)#hknpzeeu";
    private const string UserFirstReceiveAddress = "bc1qhlx7s0lpn965a4gx7n2nvsrz80aazwa8u36nsf";
    private const string UserFirstChangeAddress = "bc1qy7njvnvslugg94ty63nz32xknrm4uwccyyxg73";

    [Fact]
    public void Parse_WithBitBoxDescriptorFromTheApp_DerivesItsAddresses()
    {
        var descriptor = WatchOnlyDescriptor.Parse(UserDescriptor);

        Assert.Equal(UserFirstReceiveAddress, descriptor.DeriveAddress(0, 0));
        Assert.Equal(UserFirstChangeAddress, descriptor.DeriveAddress(1, 0));
    }

    [Fact]
    public void Parse_WithMarkdownEscapedDescriptor_StripsTheEscaping()
    {
        var escaped = UserDescriptor
            .Replace("[", "\\[", StringComparison.Ordinal)
            .Replace("]", "\\]", StringComparison.Ordinal)
            .Replace("/*", "/\\*", StringComparison.Ordinal);

        var descriptor = WatchOnlyDescriptor.Parse(escaped);

        Assert.Equal(UserFirstReceiveAddress, descriptor.PrimaryAddress);
    }

    [Fact]
    public void Parse_WithZpubInsideTheDescriptor_DerivesNativeSegwitAddresses()
    {
        var descriptor = WatchOnlyDescriptor.Parse(
            $"wpkh([{Fingerprint}/84'/0'/0']{Zpub}/<0;1>/*)"
        );

        Assert.Equal(FirstReceiveAddress, descriptor.PrimaryAddress);
        Assert.Equal(FirstChangeAddress, descriptor.DeriveAddress(1, 0));
    }

    [Fact]
    public void Parse_WithBareZpub_DerivesNativeSegwitAddresses()
    {
        var descriptor = WatchOnlyDescriptor.Parse(Zpub);

        Assert.Equal([0, 1], descriptor.Branches);
        Assert.Equal(FirstReceiveAddress, descriptor.PrimaryAddress);
        Assert.Equal(FirstChangeAddress, descriptor.DeriveAddress(1, 0));
    }

    [Fact]
    public void Parse_WithBareYpub_DerivesWrappedSegwitAddresses()
    {
        var descriptor = WatchOnlyDescriptor.Parse(Ypub);

        Assert.Equal([0, 1], descriptor.Branches);
        Assert.Equal("3GtVZYzsKF6Feikdjd4bDyPdAiyeHANY9b", descriptor.PrimaryAddress);
    }

    [Fact]
    public void Parse_WithNestedSegwitDescriptor_DerivesWrappedSegwitAddresses()
    {
        var descriptor = WatchOnlyDescriptor.Parse(
            $"sh(wpkh([{Fingerprint}/49'/0'/0']{Xpub}/<0;1>/*))"
        );

        Assert.Equal("3GtVZYzsKF6Feikdjd4bDyPdAiyeHANY9b", descriptor.PrimaryAddress);
    }

    [Fact]
    public void Parse_WithTaprootDescriptor_DerivesTaprootAddresses()
    {
        var descriptor = WatchOnlyDescriptor.Parse(
            $"tr([{Fingerprint}/86'/0'/0']{Xpub}/<0;1>/*)"
        );

        Assert.Equal(
            "bc1p8knh0enfv47gmpuf66528zd4jtkgjq4sv5w5l2gqwgk8exu2ynns9g8c9m",
            descriptor.PrimaryAddress
        );
    }

    [Fact]
    public void Parse_WithoutOrigin_DerivesTheSameAddresses()
    {
        var descriptor = WatchOnlyDescriptor.Parse($"wpkh({Xpub}/<0;1>/*)");

        Assert.Equal(FirstReceiveAddress, descriptor.PrimaryAddress);
    }

    [Fact]
    public void Parse_WithUppercaseFingerprint_DerivesTheSameAddresses()
    {
        var descriptor = WatchOnlyDescriptor.Parse(
            $"wpkh([{Fingerprint.ToUpperInvariant()}/84'/0'/0']{Xpub}/<0;1>/*)"
        );

        Assert.Equal(FirstReceiveAddress, descriptor.PrimaryAddress);
    }

    [Fact]
    public void Parse_WithLabelPrefix_ExtractsTheDescriptor()
    {
        var descriptor = WatchOnlyDescriptor.Parse($"Descriptor (wpkh): {AccountDescriptor}");

        Assert.Equal(FirstReceiveAddress, descriptor.PrimaryAddress);
    }

    [Fact]
    public void Parse_WithAccountDescriptor_DerivesBothChains()
    {
        var descriptor = WatchOnlyDescriptor.Parse(AccountDescriptor);

        Assert.Equal([0, 1], descriptor.Branches);
        Assert.True(descriptor.UsesReceiveChain);
        Assert.True(descriptor.UsesChangeChain);
        Assert.Equal(FirstReceiveAddress, descriptor.PrimaryAddress);
        Assert.Equal(FirstReceiveAddress, descriptor.DeriveAddress(0, 0));
        Assert.Equal(SecondReceiveAddress, descriptor.DeriveAddress(0, 1));
        Assert.Equal(FirstChangeAddress, descriptor.DeriveAddress(1, 0));
    }

    [Fact]
    public void Parse_WithBareExtendedPublicKey_DerivesTheAccountAddresses()
    {
        var descriptor = WatchOnlyDescriptor.Parse(Xpub);

        Assert.Equal([0, 1], descriptor.Branches);
        Assert.Equal(FirstReceiveAddress, descriptor.DeriveAddress(0, 0));
        Assert.Equal(FirstChangeAddress, descriptor.DeriveAddress(1, 0));
    }

    [Fact]
    public void Parse_WithFixedReceiveBranch_OnlyScansThatBranch()
    {
        var descriptor = WatchOnlyDescriptor.Parse(
            $"wpkh([{Fingerprint}/84'/0'/0']{Xpub}/0/*)"
        );

        Assert.Equal([0], descriptor.Branches);
        Assert.True(descriptor.UsesReceiveChain);
        Assert.False(descriptor.UsesChangeChain);
        Assert.Equal(FirstReceiveAddress, descriptor.PrimaryAddress);
        Assert.Throws<ArgumentOutOfRangeException>(() => descriptor.DeriveAddress(1, 0));
    }

    [Fact]
    public void Parse_IgnoresTheDescriptorChecksumWhenNormalizing()
    {
        var descriptor = WatchOnlyDescriptor.Parse($"{AccountDescriptor}#deadbeef");

        Assert.Equal(FirstReceiveAddress, descriptor.DeriveAddress(0, 0));
        Assert.Equal(AccountDescriptor + "#deadbeef", descriptor.Value);
    }

    [Fact]
    public void TryParse_WithPlainAddress_ReturnsFalse()
    {
        Assert.False(WatchOnlyDescriptor.TryParse(FirstReceiveAddress, out _));
    }

    [Theory]
    [InlineData("")]
    [InlineData("   ")]
    [InlineData("not-a-descriptor")]
    [InlineData("tpubD6NzVbkrYhZ4Yzq7a1X6F4Lb8c9uZ3sYp8b7b8c9d1e2f3g4h5i6j7k8l9m")]
    public void TryParse_WithUnsupportedValue_ReturnsFalse(string value)
    {
        Assert.False(WatchOnlyDescriptor.TryParse(value, out _));
    }
}
