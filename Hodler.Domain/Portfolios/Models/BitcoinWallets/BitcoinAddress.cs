using NBitcoin;
using NBitcoinAddress = NBitcoin.BitcoinAddress;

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

        try
        {
            NBitcoinAddress.Create(value, Network.Main);
        }
        catch (Exception exception) when (exception is FormatException or ArgumentException)
        {
            // Do not echo the supplied value: it may be a user's address.
            throw new ArgumentException("Invalid Bitcoin address format.", nameof(bitcoinAddress));
        }

        Value = value;
    }

    public override string ToString() => Value;
}
