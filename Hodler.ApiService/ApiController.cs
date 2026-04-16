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
                title: "An unexpected error occurred. Please try again later."
            )
        };
}
