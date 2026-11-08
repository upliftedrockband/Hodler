using MediatR;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace Hodler.Application.WalletConnect;

/// <summary>
/// Public client configuration for WalletConnect pairing.
/// </summary>
/// <param name="ProjectId">Reown/WalletConnect Cloud project identifier.</param>
/// <param name="RelayUrl">WalletConnect relay WebSocket URL.</param>
public record WalletConnectConfiguration(string ProjectId, string RelayUrl);

/// <summary>
/// Reads the runtime WalletConnect configuration.
/// </summary>
public record GetWalletConnectConfigurationQuery : IRequest<WalletConnectConfiguration>;

/// <summary>
/// Returns the configured project id and relay URL, falling back to the public relay.
/// </summary>
public class GetWalletConnectConfigurationQueryHandler(
    IOptions<WalletConnectOptions> options,
    ILogger<GetWalletConnectConfigurationQueryHandler> logger
) : IRequestHandler<GetWalletConnectConfigurationQuery, WalletConnectConfiguration>
{
    private const int MaxProjectIdLength = 128;

    /// <inheritdoc />
    public Task<WalletConnectConfiguration> Handle(
        GetWalletConnectConfigurationQuery request,
        CancellationToken cancellationToken
    )
    {
        var configuredProjectId = options.Value.ProjectId?.Trim() ?? string.Empty;
        var projectId = IsValidProjectId(configuredProjectId)
            ? configuredProjectId
            : string.Empty;

        if (configuredProjectId.Length > 0 && projectId.Length == 0)
        {
            logger.LogWarning(
                "Ignoring the configured WalletConnect project id because it is not a valid identifier."
            );
        }

        var relayUrl = ResolveRelayUrl(options.Value.RelayUrl);

        return Task.FromResult(new WalletConnectConfiguration(projectId, relayUrl));
    }

    private string ResolveRelayUrl(string? configuredRelayUrl)
    {
        var value = configuredRelayUrl?.Trim() ?? string.Empty;
        if (value.Length == 0)
            return WalletConnectOptions.DefaultRelayUrl;

        if (IsValidRelayUrl(value))
            return value;

        logger.LogWarning(
            "Ignoring the configured WalletConnect relay URL because it is not a secure WebSocket endpoint."
        );
        return WalletConnectOptions.DefaultRelayUrl;
    }

    private static bool IsValidProjectId(string value) =>
        value.Length is > 0 and <= MaxProjectIdLength
        && value.All(character =>
            char.IsAsciiLetterOrDigit(character) || character is '-' or '_'
        );

    private static bool IsValidRelayUrl(string value) =>
        Uri.TryCreate(value, UriKind.Absolute, out var uri)
        && string.IsNullOrEmpty(uri.UserInfo)
        && string.IsNullOrEmpty(uri.Fragment)
        && (uri.Scheme == Uri.UriSchemeWss
            || (uri.Scheme == Uri.UriSchemeWs && uri.IsLoopback));
}
