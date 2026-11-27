using Hodler.Application.WalletConnect;
using Hodler.Contracts.WalletConnect;
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;

namespace Hodler.ApiService.Configuration;

/// <summary>
/// Exposes public runtime configuration that the web client needs before it can
/// create a WalletConnect pairing.
/// </summary>
[Route("api/config")]
public class ConfigurationController(IMediator mediator) : ApiController
{
    /// <summary>
    /// Returns the public WalletConnect configuration so self-hosted deployments can
    /// change the Reown project id and relay without rebuilding the Flutter client.
    /// </summary>
    [HttpGet("walletconnect")]
    [AllowAnonymous]
    [EnableRateLimiting(ServiceConstants.RateLimitPublicConfig)]
    [ProducesResponseType(typeof(WalletConnectConfigurationDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status429TooManyRequests)]
    public async Task<IActionResult> GetWalletConnectConfigurationAsync(
        CancellationToken cancellationToken = default
    )
    {
        var configuration = await mediator.Send(
            new GetWalletConnectConfigurationQuery(),
            cancellationToken
        );

        return Ok(
            new WalletConnectConfigurationDto(
                configuration.ProjectId,
                configuration.RelayUrl
            )
        );
    }
}
