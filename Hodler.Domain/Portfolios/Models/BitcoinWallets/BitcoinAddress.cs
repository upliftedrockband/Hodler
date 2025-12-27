using System.Text.RegularExpressions;

namespace Hodler.Domain.Portfolios.Models.BitcoinWallets;

public partial class BitcoinAddress
{
    public string Value { get; }

    public BitcoinAddress(string bitcoinAddress)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(bitcoinAddress, nameof(bitcoinAddress));

        if (!BitcoinAddressRegex().IsMatch(bitcoinAddress))
            throw new ArgumentException($"Invalid Bitcoin address format for provided address ({bitcoinAddress}).");

        Value = bitcoinAddress;
    }

    [GeneratedRegex("^(?:bc1[a-z0-9]{25,87}|[13][1-9A-HJ-NP-Za-km-z]{25,39})$")]
    private static partial Regex BitcoinAddressRegex();

    public override string ToString() => Value;
}