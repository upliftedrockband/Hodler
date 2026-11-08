using System.Collections.ObjectModel;

namespace Hodler.Domain.Portfolios.Models.BitcoinWallets;

/// <summary>
/// A non-empty, duplicate-free set of public Bitcoin addresses that belong to one wallet.
/// The first address is treated as the wallet's primary address.
/// </summary>
public class BitcoinAddresses : ReadOnlyCollection<BitcoinAddress>
{
    /// <summary>
    /// Upper bound that keeps address import requests bounded while comfortably covering
    /// WalletConnect's recommended gap limit.
    /// </summary>
    public const int MaxAddresses = 100;

    /// <summary>
    /// Creates a validated address set. Duplicate addresses are removed while preserving order.
    /// </summary>
    /// <param name="addresses">The wallet addresses. At least one is required.</param>
    /// <exception cref="ArgumentException">The set is empty or exceeds <see cref="MaxAddresses"/>.</exception>
    public BitcoinAddresses(IEnumerable<BitcoinAddress> addresses) : base(EnsureIsValid(addresses))
    {
    }

    /// <summary>
    /// The first address of the set, used as the wallet identifier in the portfolio UI.
    /// </summary>
    public BitcoinAddress Primary => this[0];

    /// <summary>
    /// Returns whether the set contains the supplied address.
    /// </summary>
    public bool ContainsAddress(BitcoinAddress address)
    {
        ArgumentNullException.ThrowIfNull(address);

        return this.Any(candidate =>
            string.Equals(candidate.Value, address.Value, StringComparison.Ordinal));
    }

    /// <summary>
    /// Creates an address set from raw address values.
    /// </summary>
    public static BitcoinAddresses From(IEnumerable<string> addresses)
    {
        ArgumentNullException.ThrowIfNull(addresses);

        return new BitcoinAddresses(
            addresses.Select(address => new BitcoinAddress(address?.Trim() ?? string.Empty))
        );
    }

    private static IList<BitcoinAddress> EnsureIsValid(IEnumerable<BitcoinAddress> addresses)
    {
        ArgumentNullException.ThrowIfNull(addresses);

        var distinct = new List<BitcoinAddress>();
        var seen = new HashSet<string>(StringComparer.Ordinal);

        foreach (var address in addresses)
        {
            if (address is null || !seen.Add(address.Value))
                continue;

            distinct.Add(address);
        }

        if (distinct.Count == 0)
            throw new ArgumentException("At least one Bitcoin address is required.", nameof(addresses));

        if (distinct.Count > MaxAddresses)
            throw new ArgumentException(
                $"A wallet can have at most {MaxAddresses} Bitcoin addresses.",
                nameof(addresses)
            );

        return distinct;
    }
}
