using System.Net.Mail;
using Hodler.Application.Users.Commands.CompletePasswordChange;
using Hodler.Application.Users.Commands.Login;
using Hodler.Application.Users.Commands.Logout;
using Hodler.Application.Users.Commands.RefreshToken;
using Hodler.Application.Users.Commands.Register;
using Hodler.Application.Users.Queries.RegistrationStatus;
using Hodler.Contracts.Users.Authentication;
using Hodler.Domain.Users.Models;
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;

namespace Hodler.ApiService.Users;

/// <summary>
/// Handles JWT-based authentication for both web and mobile clients.
/// </summary>
public class AuthController(IMediator mediator) : ApiController
{
    /// <summary>
    /// Registers a new user account.
    /// </summary>
    [HttpPost("register")]
    [AllowAnonymous]
    [EnableRateLimiting(ServiceConstants.RateLimitRegister)]
    [ProducesResponseType(typeof(AuthResult), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(string), StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> Register(
        [FromBody] RegisterRequest request,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var tokens = await mediator.Send(
                new RegisterCommand(new MailAddress(request.Email), new UserPassword(request.Password)),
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
    /// Reports whether this instance currently accepts new accounts.
    /// </summary>
    [HttpGet("registration")]
    [AllowAnonymous]
    [EnableRateLimiting(ServiceConstants.RateLimitRegistrationStatus)]
    [ProducesResponseType(typeof(RegistrationStatusDto), StatusCodes.Status200OK)]
    public async Task<IActionResult> RegistrationStatus(CancellationToken cancellationToken)
    {
        try
        {
            var status = await mediator.Send(new RegistrationStatusQuery(), cancellationToken);

            return Ok(new RegistrationStatusDto
            {
                Mode = status.Mode.ToString(),
                Open = status.IsOpen
            });
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Authenticates a user and issues JWT access and refresh tokens, or a
    /// short-lived second-factor challenge when 2FA is enabled.
    /// </summary>
    [HttpPost("login")]
    [AllowAnonymous]
    [EnableRateLimiting(ServiceConstants.RateLimitLogin)]
    [ProducesResponseType(typeof(AuthResult), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(string), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> Login(
        [FromBody] LoginRequest request,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var result = await mediator.Send(
                new LoginCommand(new MailAddress(request.Email), new UserPassword(request.Password)),
                cancellationToken
            );

            return Ok(ToAuthResult(result));
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Completes a forced password change for an account that signed in with a temporary
    /// password. Returns the same result shapes as login: tokens, or a two-factor challenge
    /// when the account has second-factor authentication enabled.
    /// </summary>
    [HttpPost("password/complete")]
    [AllowAnonymous]
    [EnableRateLimiting(ServiceConstants.RateLimitPasswordChange)]
    [ProducesResponseType(typeof(AuthResult), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(string), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(string), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> CompletePasswordChange(
        [FromBody] CompletePasswordChangeRequest request,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var result = await mediator.Send(
                new CompletePasswordChangeCommand(request.PasswordChangeToken, new UserPassword(request.NewPassword)),
                cancellationToken
            );

            return Ok(ToAuthResult(result));
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    private static AuthResult ToAuthResult(LoginResult result) => new()
    {
        Status = result.RequiresTwoFactor
            ? "twoFactorRequired"
            : result.RequiresPasswordChange
                ? "passwordChangeRequired"
                : "authenticated",
        AccessToken = result.Tokens?.AccessToken,
        RefreshToken = result.Tokens?.RefreshToken,
        TwoFactorToken = result.TwoFactorChallengeToken,
        TwoFactorMethods = result.RequiresTwoFactor ? result.Methods.ToArray() : null,
        PasswordChangeToken = result.PasswordChangeToken
    };

    /// <summary>
    /// Refreshes an expired access token using a valid refresh token.
    /// </summary>
    [HttpPost("refresh")]
    [AllowAnonymous]
    [EnableRateLimiting(ServiceConstants.RateLimitRefresh)]
    [ProducesResponseType(typeof(AuthResult), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(string), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(string), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> Refresh(
        [FromBody] RefreshTokenRequest request,
        CancellationToken cancellationToken
    )
    {
        try
        {

            if (string.IsNullOrEmpty(request.AccessToken) || string.IsNullOrEmpty(request.RefreshToken))
            {
                return BadRequest("Access token and refresh token are required.");
            }

            var tokens = await mediator.Send(
                new RefreshTokenCommand(request.AccessToken, request.RefreshToken),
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
    /// Logs out the current user.
    /// </summary>
    [HttpPost("logout")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    public async Task<IActionResult> Logout(CancellationToken cancellationToken)
    {
        try
        {
            await mediator.Send(new LogoutCommand(UserId), cancellationToken);
            return Ok();
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }
}