using Hodler.Contracts.Meta;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Hodler.ApiService.Meta;

/// <summary>
/// Public build metadata of the running instance.
/// </summary>
[ApiController]
public class VersionController : ControllerBase
{
    /// <summary>
    /// Reports the API version. Anonymous on purpose: the self-hosted web
    /// client reads it before anybody signs in, and it exposes nothing but the
    /// number already visible in the image tag and the Swagger document.
    /// </summary>
    [HttpGet("api/version")]
    [AllowAnonymous]
    [ProducesResponseType(typeof(VersionResponse), StatusCodes.Status200OK)]
    public IActionResult GetVersion() =>
        Ok(new VersionResponse { Version = ServiceConstants.ApiVersion });
}
