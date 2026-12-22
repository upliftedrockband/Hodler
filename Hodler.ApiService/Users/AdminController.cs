using System.Net.Mail;
using Hodler.Application.Users.Commands.Admin;
using Hodler.Application.Users.Queries.Admin;
using Hodler.Contracts.Users.Admin;
using Hodler.Domain.Users.Models;
using MediatR;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace Hodler.ApiService.Users;

/// <summary>
/// Account administration and instance settings. Every route requires the administrator role,
/// which the first account of an instance receives automatically and which administrators can
/// grant to others.
/// </summary>
[Authorize(Roles = UserRole.Admin)]
[ProducesResponseType(StatusCodes.Status403Forbidden)]
public class AdminController(IMediator mediator) : ApiController
{
    /// <summary>Lists every account of this instance.</summary>
    [HttpGet("users")]
    [ProducesResponseType(typeof(IReadOnlyList<AdminUserDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetUsersAsync(CancellationToken cancellationToken)
    {
        try
        {
            var users = await mediator.Send(new GetUsersQuery(), cancellationToken);
            var currentUserId = UserId.ToString();

            return Ok(users.Select(user => ToDto(user, user.Id == currentUserId)).ToList());
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Creates an account with a one-time temporary password. The user must choose a new
    /// password at first sign-in.
    /// </summary>
    [HttpPost("users")]
    [ProducesResponseType(typeof(CreatedAdminUserDto), StatusCodes.Status201Created)]
    [ProducesResponseType(typeof(string), StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> CreateUserAsync(
        [FromBody] CreateAdminUserRequest request,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var created = await mediator.Send(
                new CreateUserCommand(new MailAddress(request.Email), request.IsAdmin),
                cancellationToken
            );

            return StatusCode(
                StatusCodes.Status201Created,
                new CreatedAdminUserDto
                {
                    Id = created.Id,
                    Email = created.Email,
                    TemporaryPassword = created.TemporaryPassword
                }
            );
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Replaces another account's password with a fresh temporary one and signs that account
    /// out everywhere. The user must choose a new password at next sign-in.
    /// </summary>
    [HttpPost("users/{id}/password")]
    [ProducesResponseType(typeof(TemporaryPasswordDto), StatusCodes.Status200OK)]
    [ProducesResponseType(typeof(string), StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> ResetUserPasswordAsync(string id, CancellationToken cancellationToken)
    {
        try
        {
            var temporaryPassword = await mediator.Send(
                new ResetUserPasswordCommand(UserId.ToString(), id),
                cancellationToken
            );

            return Ok(new TemporaryPasswordDto { TemporaryPassword = temporaryPassword });
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>Grants or revokes the administrator role of another account.</summary>
    [HttpPut("users/{id}/admin")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(string), StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> SetAdministratorAsync(
        string id,
        [FromBody] SetAdminRoleRequest request,
        CancellationToken cancellationToken
    )
    {
        try
        {
            await mediator.Send(new SetUserAdministratorCommand(UserId.ToString(), id, request.IsAdmin), cancellationToken);
            return NoContent();
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>Permanently deletes another account and all of its data.</summary>
    [HttpDelete("users/{id}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(typeof(string), StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> DeleteUserAsync(string id, CancellationToken cancellationToken)
    {
        try
        {
            await mediator.Send(new DeleteUserByAdminCommand(UserId.ToString(), id), cancellationToken);
            return NoContent();
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>Instance settings: the optional market feeds switch.</summary>
    [HttpGet("settings")]
    [ProducesResponseType(typeof(InstanceSettingsDto), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetSettingsAsync(CancellationToken cancellationToken)
    {
        try
        {
            var enabled = await mediator.Send(new GetMarketFeedsQuery(), cancellationToken);
            return Ok(new InstanceSettingsDto { MarketFeedsEnabled = enabled });
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Switches the optional bitcoin news and fear-and-greed feeds on or off for this instance.
    /// The choice is stored in the database and takes effect immediately.
    /// </summary>
    [HttpPut("settings")]
    [ProducesResponseType(typeof(InstanceSettingsDto), StatusCodes.Status200OK)]
    public async Task<IActionResult> SetSettingsAsync(
        [FromBody] InstanceSettingsDto request,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var enabled = await mediator.Send(new SetMarketFeedsCommand(request.MarketFeedsEnabled), cancellationToken);
            return Ok(new InstanceSettingsDto { MarketFeedsEnabled = enabled });
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    private static AdminUserDto ToDto(ManagedUser user, bool isCurrentUser) => new()
    {
        Id = user.Id,
        Email = user.Email,
        DisplayName = user.DisplayName,
        IsAdmin = user.IsAdmin,
        MustChangePassword = user.MustChangePassword,
        TwoFactorEnabled = user.TwoFactorEnabled,
        CreatedAt = user.CreatedAt,
        IsCurrentUser = isCurrentUser
    };
}
