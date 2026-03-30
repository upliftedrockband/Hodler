using Hodler.Application.Users.Commands.ConfirmEmail;
using Hodler.Application.Users.Commands.ConfirmEmailRequest;
using Hodler.Application.Users.Commands.Login;
using Hodler.Application.Users.Commands.RefreshToken;
using Hodler.Application.Users.Commands.Register;
using Hodler.Application.Users.Commands.ResetPassword;
using Hodler.Application.Users.Commands.RestPasswordRequest;
using Hodler.Contracts.Users;
using Hodler.Contracts.Users.Authantecation;
using Hodler.Domain.Users.Ports;
using Mapster;
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Hodler.ApiService.Users
{
    public class AuthController : ApiController
    {
        private readonly IMediator _mediator;
        private readonly IUserRepository _userRepository;

        public AuthController(IMediator mediator, IUserRepository userRepository)
        {
            _mediator = mediator;
            _userRepository = userRepository;
        }

        [HttpPost("Register")]
        [AllowAnonymous]
        public async Task<IActionResult> RegisterAsync(RegisterModel registerModel, CancellationToken cancellationToken)
        {
            var request = registerModel.Adapt<RegisterCommand>();
            var result = await _mediator.Send(request, cancellationToken);
            if (result.Succeeded)
                return CreatedAtAction("Login", null);
            
            // Check if user already exists
            if (result.Errors.Any(e => e.Code == "DuplicateUserName" || e.Code == "DuplicateEmail"))
                return Conflict(new { message = "User already exists", errors = result.Errors });
            
            return BadRequest(result);
        }

        [HttpPost("Login")]
        [AllowAnonymous]
        public async Task<IActionResult> LoginAsync(LoginModel loginModel, CancellationToken cancellationToken)
        {
            var request = new LoginCommand { UserNameOrEmail = loginModel.EmailOrUserName, Password = loginModel.Password };
            var result = await _mediator.Send(request, cancellationToken);
            if (result is null)
                return Unauthorized(new { message = "Invalid Credentials" });
            
            SetAuthCookies(result.Token, result.RefreshToken, result.TokenExpiresInByMinutes, result.RefreshTokenExpiresInByDays);

            var isMobileClient = IsMobileClient();
            var authResult = new AuthResult
            {
                Email = result.Email,
                UserName = result.UserName,
                UserId = result.UserId,
                Token = isMobileClient ? result.Token : null,
                RefreshToken = isMobileClient ? result.RefreshToken : null,
                TokenExpiresInByMinutes = isMobileClient ? result.TokenExpiresInByMinutes : null,
                RefreshTokenExpiresInByDays = isMobileClient ? result.RefreshTokenExpiresInByDays : null
            };
            return Ok(authResult);
        }

        [HttpPost("ResetPasswordRequest")]
        [AllowAnonymous]
        public async Task<IActionResult> ResetPasswordRequest(RestPasswordRequestCommand request, CancellationToken cancellationToken)
        {
            var result = await _mediator.Send(request, cancellationToken);
            if (result)
                return Ok();
            return NotFound("Invalid Email");
        }

        [HttpPost("ResetPassword")]
        [AllowAnonymous]
        public async Task<IActionResult> ResetPassword(ResetPasswordCommand resetPassword, CancellationToken cancellationToken)
        {
            var result = await _mediator.Send(resetPassword, cancellationToken);
            if (result)
                return Ok();
            return BadRequest("Invalid Email Or Token");
        }

        [HttpPost("ConfirmEmailRequest")]
        [AllowAnonymous]
        public async Task<IActionResult> ConfirmEmailRequest(string email, CancellationToken cancellationToken)
        {
            var baseUrl = $"{Request.Scheme}://{Request.Host}";
            var relativePath = Url.Action("ConfirmEmail");
            var resetUrl = $"{baseUrl}{relativePath}";
            var request = new ConfirmEmailRequestCommand { BaseUrl = resetUrl, Email = email };
            var result = await _mediator.Send(request, cancellationToken);
            if (result)
                return Ok();
            return NotFound("Invalid Email");
        }

        [HttpGet("ConfirmEmail")]
        [AllowAnonymous]
        public async Task<IActionResult> ConfirmEmail(string email, string token, CancellationToken cancellationToken)
        {
            var confirmEmailRequest = new ConfirmEmailCommand { Email = email, Token = token };
            var result = await _mediator.Send(confirmEmailRequest, cancellationToken);
            if (result)
                return Ok();
            return NotFound("Invalid Email Or Token");
        }

        [HttpPost("Logout")]
        public async Task<IActionResult> Logout(CancellationToken cancellationToken)
        {
            var refreshToken = Request.Cookies["RefreshToken"];
            var revokeFailed = false;

            if (!string.IsNullOrEmpty(refreshToken))
            {
                try
                {
                    var deleted = await _userRepository.DeleteRefreshTokenAsync(refreshToken, UserId, cancellationToken);
                    if (!deleted)
                    {
                        revokeFailed = true;
                    }
                }
                catch
                {
                    revokeFailed = true;
                }
            }

            Response.Cookies.Delete("jwt");
            Response.Cookies.Delete("RefreshToken");

            if (revokeFailed)
            {
                return StatusCode(500, new { message = "Failed to revoke refresh token." });
            }

            return Ok();
        }

        [HttpPost("RefreshToken")]
        [AllowAnonymous]
        public async Task<IActionResult> RefreshTokenAsync([FromBody] RefreshTokenRequest? refreshTokenRequest, CancellationToken cancellationToken)
        {
            // Support both cookie-based (web) and body-based (mobile) refresh token flows
            var refreshToken = Request.Cookies["RefreshToken"] ?? refreshTokenRequest?.RefreshToken;
            var userId = refreshTokenRequest?.UserId;

            if (string.IsNullOrEmpty(refreshToken))
                return BadRequest(new { message = "Refresh token is required" });

            // For cookie-based flow, derive userId from the refresh token record
            if (string.IsNullOrEmpty(userId))
            {
                userId = await _userRepository.FindUserIdByRefreshTokenAsync(refreshToken, cancellationToken);
                if (string.IsNullOrEmpty(userId))
                    return Unauthorized(new { message = "Invalid or expired refresh token" });
            }
            
            var request = new RefreshTokenCommand { RefreshToken = refreshToken, UserId = userId };
            var result = await _mediator.Send(request, cancellationToken);
            if (result is null)
                return Unauthorized(new { message = "Invalid Credentials" });
            
            SetAuthCookies(result.Token, result.RefreshToken, result.TokenExpiresInByMinutes, result.RefreshTokenExpiresInByDays);

            var isMobileClient = IsMobileClient();
            var authResult = new AuthResult
            {
                Email = result.Email,
                UserName = result.UserName,
                UserId = result.UserId,
                Token = isMobileClient ? result.Token : null,
                RefreshToken = isMobileClient ? result.RefreshToken : null,
                TokenExpiresInByMinutes = isMobileClient ? result.TokenExpiresInByMinutes : null,
                RefreshTokenExpiresInByDays = isMobileClient ? result.RefreshTokenExpiresInByDays : null
            };
            return Ok(authResult);
        }

        private bool IsMobileClient()
        {
            return Request.Headers.TryGetValue("X-Client-Type", out var clientType)
                   && string.Equals(clientType, "mobile", StringComparison.OrdinalIgnoreCase);
        }

        private void SetAuthCookies(string token, string refreshToken, int tokenExpiresInMinutes, int refreshTokenExpiresInDays)
        {
            Response.Cookies.Append(
                "jwt",
                token,
                new CookieOptions
                {
                    HttpOnly = true,
                    Secure = true,
                    SameSite = SameSiteMode.Strict,
                    Expires = DateTime.UtcNow.AddMinutes(tokenExpiresInMinutes),
                    Path = "/"
                });
            Response.Cookies.Append(
                "RefreshToken",
                refreshToken,
                new CookieOptions
                {
                    HttpOnly = true,
                    Secure = true,
                    SameSite = SameSiteMode.Strict,
                    Expires = DateTime.UtcNow.AddDays(refreshTokenExpiresInDays),
                    Path = "/"
                });
        }
    }
}
