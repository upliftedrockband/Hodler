using System.Diagnostics.CodeAnalysis;

namespace Hodler.Domain.CryptoExchanges.Models;

/// <summary>
/// Static metadata for one exchange Hodler can connect to.
/// </summary>
/// <param name="Name">The exchange identifier used by the API and stored transactions.</param>
/// <param name="ApiKeyName">The credential slot the exchange's API key is stored under.</param>
/// <param name="DisplayName">Human readable name shown in the UI and in failures.</param>
/// <param name="LibraryName">
/// The exchange name used by the CryptoClients.Net package (for example <c>CryptoCom</c>
/// for the exchange displayed as "Crypto.com"). Empty for exchanges that are not
/// imported through CryptoClients.Net.
/// </param>
/// <param name="RequiresSecret">Whether the exchange needs an API secret in addition to the key.</param>
/// <param name="RequiresPassphrase">Whether the exchange needs a third credential (passphrase or memo).</param>
/// <param name="UsesCryptoClients">
/// Whether the exchange's trade history is imported through a CryptoClients.Net
/// library. Kraken counts because its ledger import uses the Kraken.Net client, even
/// though it does not use the shared spot-trade API.
/// </param>
/// <param name="IsSupported">
/// Whether Hodler can import the exchange's trade history. Entries stay in the
/// catalog when this is false so stored credentials still resolve to a name, but
/// they are not offered to a user and connecting one is rejected.
/// </param>
public sealed record CryptoExchangeInfo(
    CryptoExchangeName Name,
    ApiKeyName ApiKeyName,
    string DisplayName,
    string LibraryName,
    bool RequiresSecret,
    bool RequiresPassphrase,
    bool UsesCryptoClients,
    bool IsSupported = true
);

/// <summary>
/// The exchanges Hodler supports and the credentials each one needs.
/// </summary>
/// <remarks>
/// Keep this catalog as the single source of truth for credential requirements.
/// The Flutter exchange picker mirrors the order of <see cref="CryptoExchangeName"/>;
/// everything else (secret and passphrase flags) is validated here.
/// <para>
/// OKX, BitMEX and CoinEx stay in the catalog but are not supported: the shared
/// spot-trade API cannot return their trade history, so connecting one would only
/// ever produce an empty import. They remain listed so an already stored credential
/// still resolves to its display name and can be disconnected.
/// </para>
/// </remarks>
public static class CryptoExchanges
{
    public static readonly CryptoExchangeInfo BitPanda = new(
        CryptoExchangeName.BitPanda,
        ApiKeyName.BitPanda,
        "BitPanda",
        LibraryName: string.Empty,
        RequiresSecret: false,
        RequiresPassphrase: false,
        UsesCryptoClients: false
    );

    public static readonly CryptoExchangeInfo Kraken = new(
        CryptoExchangeName.Kraken,
        ApiKeyName.Kraken,
        "Kraken",
        "Kraken",
        RequiresSecret: true,
        RequiresPassphrase: false,
        UsesCryptoClients: true
    );

    public static readonly CryptoExchangeInfo Binance = Create(CryptoExchangeName.Binance, "Binance");
    public static readonly CryptoExchangeInfo BingX = Create(CryptoExchangeName.BingX, "BingX");
    public static readonly CryptoExchangeInfo Bitfinex = Create(CryptoExchangeName.Bitfinex, "Bitfinex");

    public static readonly CryptoExchangeInfo Bitget = Create(
        CryptoExchangeName.Bitget,
        "Bitget",
        requiresPassphrase: true
    );

    public static readonly CryptoExchangeInfo BitMart = Create(
        CryptoExchangeName.BitMart,
        "BitMart",
        requiresPassphrase: true
    );

    public static readonly CryptoExchangeInfo BitMEX = Create(
        CryptoExchangeName.BitMEX,
        "BitMEX",
        isSupported: false
    );

    public static readonly CryptoExchangeInfo Bybit = Create(CryptoExchangeName.Bybit, "Bybit");
    public static readonly CryptoExchangeInfo Coinbase = Create(CryptoExchangeName.Coinbase, "Coinbase");

    public static readonly CryptoExchangeInfo CoinEx = Create(
        CryptoExchangeName.CoinEx,
        "CoinEx",
        isSupported: false
    );

    public static readonly CryptoExchangeInfo CoinW = Create(CryptoExchangeName.CoinW, "CoinW");
    public static readonly CryptoExchangeInfo CryptoCom = Create(CryptoExchangeName.CryptoCom, "Crypto.com");

    public static readonly CryptoExchangeInfo DeepCoin = Create(
        CryptoExchangeName.DeepCoin,
        "DeepCoin",
        requiresPassphrase: true
    );

    public static readonly CryptoExchangeInfo GateIo = Create(CryptoExchangeName.GateIo, "Gate.io");
    public static readonly CryptoExchangeInfo HTX = Create(CryptoExchangeName.HTX, "HTX");
    public static readonly CryptoExchangeInfo HyperLiquid = Create(CryptoExchangeName.HyperLiquid, "HyperLiquid");

    public static readonly CryptoExchangeInfo Kucoin = Create(
        CryptoExchangeName.Kucoin,
        "Kucoin",
        requiresPassphrase: true
    );

    public static readonly CryptoExchangeInfo Mexc = Create(CryptoExchangeName.Mexc, "Mexc");

    public static readonly CryptoExchangeInfo OKX = Create(
        CryptoExchangeName.OKX,
        "OKX",
        requiresPassphrase: true,
        isSupported: false
    );

    public static readonly CryptoExchangeInfo Toobit = Create(CryptoExchangeName.Toobit, "Toobit");

    public static readonly CryptoExchangeInfo WhiteBit = Create(CryptoExchangeName.WhiteBit, "WhiteBit");
    public static readonly CryptoExchangeInfo XT = Create(CryptoExchangeName.XT, "XT");

    /// <summary>Every exchange in picker order, supported or not.</summary>
    public static IReadOnlyList<CryptoExchangeInfo> All { get; } =
    [
        BitPanda,
        Kraken,
        Binance,
        BingX,
        Bitfinex,
        Bitget,
        BitMart,
        BitMEX,
        Bybit,
        Coinbase,
        CoinEx,
        CoinW,
        CryptoCom,
        DeepCoin,
        GateIo,
        HTX,
        HyperLiquid,
        Kucoin,
        Mexc,
        OKX,
        Toobit,
        WhiteBit,
        XT
    ];

    /// <summary>Every exchange Hodler can actually import a trade history from.</summary>
    public static IReadOnlyList<CryptoExchangeInfo> Supported { get; } =
        All.Where(exchange => exchange.IsSupported).ToList();

    private static readonly IReadOnlyDictionary<CryptoExchangeName, CryptoExchangeInfo> ByName =
        All.ToDictionary(exchange => exchange.Name);

    private static readonly IReadOnlyDictionary<ApiKeyName, CryptoExchangeInfo> ByApiKeyName =
        All.ToDictionary(exchange => exchange.ApiKeyName);

    /// <summary>
    /// Looks up the catalog entry for an exchange.
    /// </summary>
    public static CryptoExchangeInfo Get(CryptoExchangeName name) =>
        TryGet(name, out var exchange)
            ? exchange
            : throw new ArgumentOutOfRangeException(nameof(name), name, "Unknown crypto exchange.");

    /// <summary>
    /// Looks up the catalog entry for an exchange without throwing.
    /// </summary>
    public static bool TryGet(CryptoExchangeName name, [NotNullWhen(true)] out CryptoExchangeInfo? exchange) =>
        ByName.TryGetValue(name, out exchange);

    /// <summary>
    /// Looks up the exchange that owns a stored API credential.
    /// </summary>
    public static CryptoExchangeInfo GetByApiKeyName(ApiKeyName apiKeyName) =>
        ByApiKeyName.TryGetValue(apiKeyName, out var exchange)
            ? exchange
            : throw new ArgumentOutOfRangeException(nameof(apiKeyName), apiKeyName, "Unknown API key.");

    /// <summary>
    /// Looks up the exchange that owns a stored API credential without throwing.
    /// </summary>
    public static bool TryGetByApiKeyName(
        ApiKeyName apiKeyName,
        [NotNullWhen(true)] out CryptoExchangeInfo? exchange
    ) => ByApiKeyName.TryGetValue(apiKeyName, out exchange);

    /// <summary>
    /// Resolves the credential slot for a client-supplied exchange name.
    /// Clients may send the enum member name (<c>CryptoCom</c>), the display name
    /// (<c>Crypto.com</c>) or the numeric exchange id; the Flutter client sends the
    /// display name, which is not a valid enum member for every exchange.
    /// </summary>
    public static bool TryParseApiKeyName(string? value, out ApiKeyName apiKeyName)
    {
        apiKeyName = default;

        if (string.IsNullOrWhiteSpace(value))
            return false;

        var trimmed = value.Trim();

        if (Enum.TryParse<ApiKeyName>(trimmed, ignoreCase: true, out var parsed)
            && Enum.IsDefined(parsed))
        {
            apiKeyName = parsed;
            return true;
        }

        var exchange = All.FirstOrDefault(candidate =>
            string.Equals(candidate.DisplayName, trimmed, StringComparison.OrdinalIgnoreCase)
        );

        if (exchange is not null)
        {
            apiKeyName = exchange.ApiKeyName;
            return true;
        }

        return false;
    }

    private static CryptoExchangeInfo Create(
        CryptoExchangeName name,
        string libraryName,
        bool requiresPassphrase = false,
        bool isSupported = true
    ) =>
        new(
            name,
            (ApiKeyName)(int)name,
            name switch
            {
                CryptoExchangeName.CryptoCom => "Crypto.com",
                CryptoExchangeName.GateIo => "Gate.io",
                _ => name.ToString()
            },
            libraryName,
            RequiresSecret: true,
            RequiresPassphrase: requiresPassphrase,
            UsesCryptoClients: true,
            IsSupported: isSupported
        );
}
