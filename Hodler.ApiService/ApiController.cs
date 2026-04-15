using System.IdentityModel.Tokens.Jwt;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Models;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Hodler.ApiService;

[ApiController]
[Authorize]
[Route("api/[controller]")]
public class ApiController : ControllerBase
{
    protected UserId UserId => new(Guid.Parse(
        HttpContext.User.FindFirst(JwtRegisteredClaimNames.Sub)!.Value));

    /// <summary>
    /// Returns true when the request comes from a mobile client (X-Client-Type: mobile header present).
    /// Defaults to false (web behavior) when the header is absent or has any other value.
    /// </summary>
    protected bool IsMobileClient =>
        Request.Headers.TryGetValue(ServiceConstants.ClientTypeHeader, out var clientType)
        && clientType.ToString().Equals(ServiceConstants.MobileClientType, StringComparison.OrdinalIgnoreCase);

    protected IActionResult HandleException(Exception exception) =>
        exception switch
        {
            AuthenticationException ex => Unauthorized(ex.Message),
            RegistrationException ex => BadRequest(ex.Message),
            DomainException domainException => BadRequest(domainException.Failure.Message),
            FormatException => BadRequest("Invalid email address format."),
            ArgumentException => BadRequest("Invalid request data."),
            _ => Problem(
                statusCode: StatusCodes.Status500InternalServerError,
                title: "An unexpected error occurred. Please try again later.",
                detail: exception.Message
            )
        };
}