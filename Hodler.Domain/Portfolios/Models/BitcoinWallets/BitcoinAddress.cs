using System.Text.RegularExpressions;

namespace Hodler.Domain.Portfolios.Models.BitcoinWallets;

public partial class BitcoinAddress
{
    public string Value { get; }

    public BitcoinAddress(string bitcoinAddress)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(bitcoinAddress, nameof(bitcoinAddress));

        var value = bitcoinAddress.Trim();

        // Bech32 and Bech32m (BIP173/BIP350) are case-insensitive, so an address copied from a
        // wallet or QR code in uppercase must resolve to the same on-chain address. Canonicalize
        // it to lowercase before validating and storing it; Base58 addresses (legacy and P2SH)
        // are case-sensitive and stay exactly as supplied.
        if (value.StartsWith("bc1", StringComparison.OrdinalIgnoreCase))
            value = value.ToLowerInvariant();

        if (!BitcoinAddressRegex().IsMatch(value))
            throw new ArgumentException($"Invalid Bitcoin address format for provided address ({bitcoinAddress}).");

        Value = value;
    }

    [GeneratedRegex("^(?:bc1[a-z0-9]{25,87}|[13][1-9A-HJ-NP-Za-km-z]{25,39})$")]
    private static partial Regex BitcoinAddressRegex();

    public override string ToString() => Value;
}