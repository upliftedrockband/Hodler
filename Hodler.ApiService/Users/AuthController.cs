using System.Net.Mail;
using Hodler.Application.Users.Commands.Login;
using Hodler.Application.Users.Commands.Logout;
using Hodler.Application.Users.Commands.RefreshToken;
using Hodler.Application.Users.Commands.Register;
using Hodler.Contracts.Users.Authentication;
using Hodler.Domain.Users.Models;
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Hodler.ApiService.Users;

/// <summary>
/// Handles JWT-based authentication for both web and mobile clients.
/// Web clients receive tokens via HttpOnly cookies.
/// Mobile clients (X-Client-Type: mobile) receive tokens in the response body.
/// </summary>
public class AuthController(IMediator mediator) : ApiController
{
    /// <summary>
    /// Registers a new user account.
    /// </summary>
    [HttpPost("register")]
    [AllowAnonymous]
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

            return BuildAuthResponse(tokens);
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Authenticates a user and issues JWT access and refresh tokens.
    /// </summary>
    [HttpPost("login")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(AuthResult), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(string), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> Login(
        [FromBody] LoginRequest request,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var tokens = await mediator.Send(
                new LoginCommand(new MailAddress(request.Email), new UserPassword(request.Password)),
                cancellationToken
            );

            return BuildAuthResponse(tokens);
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Refreshes an expired access token using a valid refresh token.
    /// Web clients send the refresh token via cookie; mobile clients send it in the request body.
    /// </summary>
    [HttpPost("refresh")]
    [AllowAnonymous]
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
            // Both web and mobile derive the user identity from the expired access token.
            // Web: expired access token comes from the jwt cookie; refresh token from the refresh_token cookie.
            // Mobile: both come from the request body.
            var expiredAccessToken = IsMobileClient
                ? request.AccessToken
                : Request.Cookies[ServiceConstants.AccessTokenCookie];

            var refreshToken = IsMobileClient
                ? request.RefreshToken
                : Request.Cookies[ServiceConstants.RefreshTokenCookie];

            if (string.IsNullOrEmpty(expiredAccessToken) || string.IsNullOrEmpty(refreshToken))
                return BadRequest("Access token and refresh token are required.");

            var tokens = await mediator.Send(
                new RefreshTokenCommand(expiredAccessToken, refreshToken),
                cancellationToken
            );

            return BuildAuthResponse(tokens);
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Logs out the current user by revoking the refresh token and clearing cookies.
    /// </summary>
    [HttpPost("logout")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    public async Task<IActionResult> Logout(CancellationToken cancellationToken)
    {
        try
        {
            await mediator.Send(new LogoutCommand(UserId), cancellationToken);

            Response.Cookies.Delete(ServiceConstants.AccessTokenCookie);
            Response.Cookies.Delete(ServiceConstants.RefreshTokenCookie);

            return Ok();
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    private IActionResult BuildAuthResponse(AuthTokens tokens)
    {
        if (IsMobileClient)
        {
            return Ok(new AuthResult
            {
                AccessToken = tokens.AccessToken,
                RefreshToken = tokens.RefreshToken
            });
        }

        // Web: deliver tokens via HttpOnly cookies
        var isDevEnv = HttpContext.RequestServices
            .GetRequiredService<IWebHostEnvironment>()
            .IsDevelopment();

        var baseCookieOptions = new CookieOptions
        {
            HttpOnly = true,
            SameSite = SameSiteMode.None,
            Secure = !isDevEnv,
            Path = "/"
        };

        Response.Cookies.Append(ServiceConstants.AccessTokenCookie, tokens.AccessToken, new CookieOptions
        {
            HttpOnly = baseCookieOptions.HttpOnly,
            SameSite = baseCookieOptions.SameSite,
            Secure = baseCookieOptions.Secure,
            Path = baseCookieOptions.Path,
            Expires = tokens.AccessTokenExpiry
        });

        Response.Cookies.Append(ServiceConstants.RefreshTokenCookie, tokens.RefreshToken, new CookieOptions
        {
            HttpOnly = baseCookieOptions.HttpOnly,
            SameSite = baseCookieOptions.SameSite,
            Secure = baseCookieOptions.Secure,
            Path = baseCookieOptions.Path,
            Expires = tokens.RefreshTokenExpiry
        });

        return Ok(new AuthResult());
    }
}
