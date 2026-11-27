namespace Hodler.Contracts.WalletConnect;

/// <summary>
/// Runtime WalletConnect configuration consumed by the web and mobile clients.
/// </summary>
/// <param name="ProjectId">Reown/WalletConnect Cloud project identifier.</param>
/// <param name="RelayUrl">WalletConnect relay WebSocket URL.</param>
public record WalletConnectConfigurationDto(string ProjectId, string RelayUrl);
