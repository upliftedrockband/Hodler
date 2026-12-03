using System.Globalization;

namespace Hodler.Domain.Portfolios.Models.BitcoinWallets;

public sealed class WalletIcon
{
    private const string BrandPrefix = "brand:";
    private const int MaxLength = 64;
    private const int MaxIndexLength = 3;
    private const int MaxBrandLength = 32;

    public string Value { get; }

    /// <summary>
    /// Whether this icon names a wallet brand (for example <c>brand:coldcard</c>) rather than a
    /// generic glyph. A brand mark stays the wallet's identity even when the user picks a custom
    /// avatar, so it is remembered separately from <see cref="Value"/>.
    /// </summary>
    public bool IsBrand => Value.StartsWith(BrandPrefix, StringComparison.Ordinal);

    public WalletIcon(string value)
    {
        if (string.IsNullOrWhiteSpace(value))
            throw new ArgumentException("Icon must not be empty.");

        var icon = value.Trim();

        if (icon.Length > MaxLength)
            throw new ArgumentException("Icon code is too long.");

        // Clients store one of three avatar codes: a single-grapheme emoji
        // (legacy), a decimal index into the app's icon set ("0".."25"), or a
        // wallet-brand code such as "brand:coldcard". Only the legacy emoji
        // form has to be a single grapheme; the other two are multi-character
        // by design.
        if (!IsIconIndex(icon) && !IsBrandCode(icon) && !IsSingleGrapheme(icon))
            throw new ArgumentException(
                "Icon must be a single emoji, an icon index, or a brand code."
            );

        Value = icon;
    }

    private static bool IsSingleGrapheme(string value)
    {
        var textEnum = StringInfo.GetTextElementEnumerator(value);
        var count = 0;

        while (textEnum.MoveNext())
            count++;

        return count == 1;
    }

    private static bool IsIconIndex(string value) =>
        value.Length <= MaxIndexLength && value.All(char.IsAsciiDigit);

    private static bool IsBrandCode(string value)
    {        if (!value.StartsWith(BrandPrefix, StringComparison.Ordinal))
            return false;

        var slug = value.AsSpan(BrandPrefix.Length);

        if (slug.IsEmpty || slug.Length > MaxBrandLength)
            return false;

        foreach (var character in slug)
        {
            if (!char.IsAsciiLetterOrDigit(character) && character != '-' && character != '_')
                return false;
        }

        return true;
    }

    public override string ToString() => Value;
    public override bool Equals(object? obj) => obj is WalletIcon other && Value == other.Value;
    public override int GetHashCode() => Value.GetHashCode();
}
