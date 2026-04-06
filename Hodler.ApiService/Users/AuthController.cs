using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using Hodler.ApiService.Auth;
using Hodler.Contracts.Users.Authentication;
using Hodler.Integration.Repositories.Users.Entities;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;

namespace Hodler.ApiService.Users;

/// <summary>
/// Handles JWT-based authentication for both web and mobile clients.
/// Web clients receive tokens via HttpOnly cookies.
/// Mobile clients (X-Client-Type: mobile) receive tokens in the response body.
/// </summary>
[ApiController]
[Route("api/[controller]")]
public class AuthController(
    UserManager<User> userManager,
    IJwtService jwtService,
    IOptions<JwtSettings> jwtOptions
) : ControllerBase
{
    private readonly JwtSettings _jwtSettings = jwtOptions.Value;

    private bool IsMobileClient =>
        Request.Headers.TryGetValue("X-Client-Type", out var clientType)
        && clientType.ToString().Equals("mobile", StringComparison.OrdinalIgnoreCase);

    /// <summary>
    /// Registers a new user account.
    /// </summary>
    [HttpPost("register")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(AuthResult), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(AuthResult), StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> Register(
        [FromBody] RegisterRequest request,
        CancellationToken cancellationToken
    )
    {
        var user = new User
        {
            UserName = request.Email,
            Email = request.Email,
        };

        var result = await userManager.CreateAsync(user, request.Password);

        if (!result.Succeeded)
        {
            return BadRequest(new AuthResult
            {
                Successful = false,
                Error = string.Join("; ", result.Errors.Select(e => e.Description))
            });
        }

        var (accessToken, refreshToken) = await IssueTokensAsync(user, cancellationToken);
        return BuildAuthResponse(accessToken, refreshToken);
    }

    /// <summary>
    /// Authenticates a user and issues JWT access and refresh tokens.
    /// </summary>
    [HttpPost("login")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(AuthResult), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(AuthResult), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> Login(
        [FromBody] LoginRequest request,
        CancellationToken cancellationToken
    )
    {
        var user = await userManager.FindByEmailAsync(request.Email);

        if (user is null || !await userManager.CheckPasswordAsync(user, request.Password))
        {
            return Unauthorized(new AuthResult
            {
                Successful = false,
                Error = "Invalid email or password."
            });
        }

        var (accessToken, refreshToken) = await IssueTokensAsync(user, cancellationToken);
        return BuildAuthResponse(accessToken, refreshToken);
    }

    /// <summary>
    /// Refreshes an expired access token using a valid refresh token.
    /// Web clients send the refresh token via cookie; mobile clients send it in the request body.
    /// </summary>
    [HttpPost("refresh")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(AuthResult), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(AuthResult), StatusCodes.Status400BadRequest)]
    [ProducesResponseType(typeof(AuthResult), StatusCodes.Status401Unauthorized)]
    public async Task<IActionResult> Refresh(
        [FromBody] RefreshTokenRequest request,
        CancellationToken cancellationToken
    )
    {
        string? userId = null;
        string? incomingRefreshToken = null;

        if (IsMobileClient)
        {
            // Mobile: extract userId from the (expired) access token in the request body
            if (string.IsNullOrEmpty(request.AccessToken) || string.IsNullOrEmpty(request.RefreshToken))
                return BadRequest(new AuthResult { Successful = false, Error = "AccessToken and RefreshToken are required for mobile clients." });

            var principal = jwtService.ValidateAccessToken(request.AccessToken);
            userId = principal?.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            incomingRefreshToken = request.RefreshToken;
        }
        else
        {
            // Web: refresh token comes from cookie; userId from the jwt cookie's claims
            incomingRefreshToken = Request.Cookies["refresh_token"];

            if (string.IsNullOrEmpty(incomingRefreshToken))
                return BadRequest(new AuthResult { Successful = false, Error = "Refresh token cookie is missing." });

            // Derive userId from the (possibly expired) jwt cookie
            var jwtCookie = Request.Cookies["jwt"];
            if (!string.IsNullOrEmpty(jwtCookie))
            {
                var principal = jwtService.ValidateAccessToken(jwtCookie);
                userId = principal?.FindFirst(ClaimTypes.NameIdentifier)?.Value;
            }
        }

        if (string.IsNullOrEmpty(userId))
            return Unauthorized(new AuthResult { Successful = false, Error = "Unable to identify user from token." });

        var user = await userManager.FindByIdAsync(userId);
        if (user is null)
            return Unauthorized(new AuthResult { Successful = false, Error = "User not found." });

        if (!IsRefreshTokenValid(user, incomingRefreshToken))
            return Unauthorized(new AuthResult { Successful = false, Error = "Invalid or expired refresh token." });

        var (accessToken, newRefreshToken) = await IssueTokensAsync(user, cancellationToken);
        return BuildAuthResponse(accessToken, newRefreshToken);
    }

    /// <summary>
    /// Logs out the current user by revoking the refresh token and clearing cookies.
    /// </summary>
    [HttpPost("logout")]
    [Authorize]
    [ProducesResponseType(StatusCodes.Status200OK)]
    public async Task<IActionResult> Logout(CancellationToken cancellationToken)
    {
        var userId = User.FindFirst(ClaimTypes.NameIdentifier)?.Value;
        if (!string.IsNullOrEmpty(userId))
        {
            var user = await userManager.FindByIdAsync(userId);
            if (user is not null)
            {
                user.RefreshTokenHash = null;
                user.RefreshTokenExpiry = null;
                await userManager.UpdateAsync(user);
            }
        }

        Response.Cookies.Delete("jwt");
        Response.Cookies.Delete("refresh_token");

        return Ok();
    }

    private async Task<(string accessToken, string refreshToken)> IssueTokensAsync(
        User user,
        CancellationToken cancellationToken
    )
    {
        var roles = await userManager.GetRolesAsync(user);
        var accessToken = jwtService.GenerateAccessToken(user.Id, user.Email!, roles);
        var refreshToken = jwtService.GenerateRefreshToken();

        user.RefreshTokenHash = HashToken(refreshToken);
        user.RefreshTokenExpiry = DateTimeOffset.UtcNow.AddDays(_jwtSettings.RefreshTokenExpiryDays);
        await userManager.UpdateAsync(user);

        return (accessToken, refreshToken);
    }

    private IActionResult BuildAuthResponse(string accessToken, string refreshToken)
    {
        if (IsMobileClient)
        {
            return Ok(new AuthResult
            {
                Successful = true,
                AccessToken = accessToken,
                RefreshToken = refreshToken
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

        Response.Cookies.Append("jwt", accessToken, new CookieOptions
        {
            HttpOnly = baseCookieOptions.HttpOnly,
            SameSite = baseCookieOptions.SameSite,
            Secure = baseCookieOptions.Secure,
            Path = baseCookieOptions.Path,
            Expires = DateTimeOffset.UtcNow.AddMinutes(_jwtSettings.AccessTokenExpiryMinutes)
        });

        Response.Cookies.Append("refresh_token", refreshToken, new CookieOptions
        {
            HttpOnly = baseCookieOptions.HttpOnly,
            SameSite = baseCookieOptions.SameSite,
            Secure = baseCookieOptions.Secure,
            Path = baseCookieOptions.Path,
            Expires = DateTimeOffset.UtcNow.AddDays(_jwtSettings.RefreshTokenExpiryDays)
        });

        return Ok(new AuthResult { Successful = true });
    }

    private static bool IsRefreshTokenValid(User user, string incomingToken)
    {
        if (string.IsNullOrEmpty(user.RefreshTokenHash) || user.RefreshTokenExpiry is null)
            return false;

        if (user.RefreshTokenExpiry < DateTimeOffset.UtcNow)
            return false;

        return CryptographicOperations.FixedTimeEquals(
            Encoding.UTF8.GetBytes(HashToken(incomingToken)),
            Encoding.UTF8.GetBytes(user.RefreshTokenHash));
    }

    private static string HashToken(string token)
    {
        var bytes = SHA256.HashData(Encoding.UTF8.GetBytes(token));
        return Convert.ToHexString(bytes);
    }
}
