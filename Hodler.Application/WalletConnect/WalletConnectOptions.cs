namespace Hodler.Application.WalletConnect;

/// <summary>
/// Runtime WalletConnect configuration exposed to the web client.
/// </summary>
public class WalletConnectOptions
{
    /// <summary>
    /// Configuration section name.
    /// </summary>
    public const string SectionName = "WalletConnect";

    /// <summary>
    /// Default WalletConnect relay used when no override is configured.
    /// </summary>
    public const string DefaultRelayUrl = "wss://relay.walletconnect.com";

    /// <summary>
    /// Reown/WalletConnect Cloud project identifier.
    /// </summary>
    public string ProjectId { get; set; } = string.Empty;

    /// <summary>
    /// WalletConnect relay WebSocket URL. This is a relay, not the Hodler API URL.
    /// </summary>
    public string RelayUrl { get; set; } = DefaultRelayUrl;
}
