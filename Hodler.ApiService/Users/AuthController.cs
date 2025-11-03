using Hodler.Application.Users.Commands.ConfirmEmail;
using Hodler.Application.Users.Commands.ConfirmEmailRequest;
using Hodler.Application.Users.Commands.Login;
using Hodler.Application.Users.Commands.RefreshToken;
using Hodler.Application.Users.Commands.Register;
using Hodler.Application.Users.Commands.ResetPassword;
using Hodler.Application.Users.Commands.RestPasswordRequest;
using Hodler.Contracts.Users;
using Hodler.Contracts.Users.Authantecation;
using Mapster;
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Hodler.ApiService.Users
{
    public class AuthController : ApiController
    {
        private readonly IMediator _mediator;

        public AuthController(IMediator mediator)
        {
            _mediator = mediator;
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
            
            Response.Cookies.Append(
                "jwt",
                result.Token,
                new CookieOptions
                {
                    HttpOnly = true,
                    Secure = true,
                    SameSite = SameSiteMode.Strict,
                    Expires = DateTime.UtcNow.AddMinutes(result.TokenExpiresInByMinutes),
                    Path = "/"
                });
            Response.Cookies.Append(
                "RefreshToken",
                result.RefreshToken,
                new CookieOptions
                {
                    HttpOnly = true,
                    Secure = true,
                    SameSite = SameSiteMode.Strict,
                    Expires = DateTime.UtcNow.AddDays(result.RefreshTokenExpiresInByDays),
                    Path = "/"
                });
            var authResult = new AuthResult
            {
                Email = result.Email,
                UserName = result.UserName,
                UserId = result.UserId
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
        public  IActionResult Logout(CancellationToken cancellationToken)
        {
            var token = Request.Cookies["jwt"];
            var refreshToken = Request.Cookies["RefreshToken"];
            Response.Cookies.Delete("jwt");
            Response.Cookies.Delete("RefreshToken");
            return Ok();
        }
        [HttpPost("RefreshToken/{userId}")]
        [AllowAnonymous]
        public async Task<IActionResult> RefreshTokenAsync(string userId, CancellationToken cancellationToken)
        {
            var refreshToken = Request.Cookies["RefreshToken"];
            if (refreshToken is null)
                return Unauthorized(new { message = "Refresh token is missing" });
            
            var request = new RefreshTokenCommand { RefreshToken = refreshToken, UserId = userId };
            var result = await _mediator.Send(request, cancellationToken);
            if (result is null)
                return Unauthorized(new { message = "Invalid Credentials" });
            
            Response.Cookies.Append(
                "jwt",
                result.Token,
                new CookieOptions
                {
                    HttpOnly = true,
                    Secure = true,
                    SameSite = SameSiteMode.Strict,
                    Expires = DateTime.UtcNow.AddMinutes(result.TokenExpiresInByMinutes),
                    Path = "/"
                });
            Response.Cookies.Append(
                "RefreshToken",
                result.RefreshToken,
                new CookieOptions
                {
                    HttpOnly = true,
                    Secure = true,
                    SameSite = SameSiteMode.Strict,
                    Expires = DateTime.UtcNow.AddDays(result.RefreshTokenExpiresInByDays),
                    Path = "/"
                });
            var authResult = new AuthResult
            {
                Email = result.Email,
                UserName = result.UserName,
                UserId = result.UserId
            };
            return Ok(authResult);
        }

    }
}
