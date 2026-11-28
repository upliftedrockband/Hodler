using Hodler.Application.Users.Commands.TwoFactor;
using Hodler.Contracts.Users.Authentication;
using Hodler.Contracts.Users.Authentication.TwoFactor;
using Hodler.Domain.Users.Models;
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;

namespace Hodler.ApiService.Users;

/// <summary>
/// TOTP-based two-factor authentication and recovery-code management.
/// </summary>
[Route("api/Auth/2fa")]
public class TwoFactorController(IMediator mediator) : ApiController
{
    /// <summary>
    /// Completes the second factor with a TOTP or recovery code.
    /// </summary>
    [HttpPost("verify")]
    [AllowAnonymous]
    [EnableRateLimiting(ServiceConstants.RateLimitTwoFactor)]
    [ProducesResponseType(typeof(AuthResult), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(string), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> Verify(
        [FromBody] VerifyTwoFactorRequest request,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var tokens = await mediator.Send(
                new VerifyTwoFactorCommand(
                    request.TwoFactorToken,
                    request.Code,
                    request.Method
                ),
                cancellationToken
            );

            return Ok(new AuthResult
            {
                Status = "authenticated",
                AccessToken = tokens.AccessToken,
                RefreshToken = tokens.RefreshToken
            });
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Returns the current 2FA state for the signed-in account.
    /// </summary>
    [HttpGet]
    [EnableRateLimiting(ServiceConstants.RateLimitTwoFactor)]
    [ProducesResponseType(typeof(TwoFactorStatusResult), StatusCodes.Status200OK)]
    public async Task<IActionResult> Status(CancellationToken cancellationToken)
    {
        try
        {
            var state = await mediator.Send(
                new GetTwoFactorStatusQuery(UserId.Value.ToString()),
                cancellationToken
            );

            return Ok(new TwoFactorStatusResult
            {
                TotpEnabled = state.TotpEnabled,
                RecoveryCodesRemaining = state.RecoveryCodesRemaining,
                Methods = state.Methods.ToArray()
            });
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Creates or returns the authenticator key and otpauth URI.
    /// </summary>
    [HttpPost("totp/setup")]
    [EnableRateLimiting(ServiceConstants.RateLimitTwoFactor)]
    [ProducesResponseType(typeof(TotpSetupResult), StatusCodes.Status200OK)]
    public async Task<IActionResult> BeginSetup(CancellationToken cancellationToken)
    {
        try
        {
            var setup = await mediator.Send(
                new BeginTotpSetupCommand(UserId.Value.ToString()),
                cancellationToken
            );

            return Ok(new TotpSetupResult
            {
                SharedKey = setup.SharedKey,
                AuthenticatorUri = setup.AuthenticatorUri
            });
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Confirms the authenticator code, enables 2FA, and returns recovery codes.
    /// </summary>
    [HttpPost("totp/enable")]
    [EnableRateLimiting(ServiceConstants.RateLimitTwoFactor)]
    [ProducesResponseType(typeof(RecoveryCodesResult), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(string), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> Enable(
        [FromBody] EnableTotpRequest request,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var recoveryCodes = await mediator.Send(
                new EnableTotpCommand(UserId.Value.ToString(), request.Code),
                cancellationToken
            );

            return Ok(new RecoveryCodesResult
            {
                RecoveryCodes = recoveryCodes.ToArray()
            });
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Disables 2FA after verifying the password and a current code.
    /// </summary>
    [HttpPost("disable")]
    [EnableRateLimiting(ServiceConstants.RateLimitTwoFactor)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(string), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> Disable(
        [FromBody] DisableTwoFactorRequest request,
        CancellationToken cancellationToken
    )
    {
        try
        {
            await mediator.Send(
                new DisableTwoFactorCommand(
                    UserId.Value.ToString(),
                    request.Password,
                    request.Code
                ),
                cancellationToken
            );

            return NoContent();
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Replaces the recovery codes after verifying a current code.
    /// </summary>
    [HttpPost("recovery-codes")]
    [EnableRateLimiting(ServiceConstants.RateLimitTwoFactor)]
    [ProducesResponseType(typeof(RecoveryCodesResult), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(string), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> RegenerateRecoveryCodes(
        [FromBody] RegenerateRecoveryCodesRequest request,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var recoveryCodes = await mediator.Send(
                new RegenerateRecoveryCodesCommand(
                    UserId.Value.ToString(),
                    request.Code
                ),
                cancellationToken
            );

            return Ok(new RecoveryCodesResult
            {
                RecoveryCodes = recoveryCodes.ToArray()
            });
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }
}
