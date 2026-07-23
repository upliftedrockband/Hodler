using Corz.Extensions.Enumeration;
using Hodler.Application.Users.Commands.AddApiKey;
using Hodler.Application.Users.Commands.ChangePassword;
using Hodler.Application.Users.Commands.UpdateProfile;
using Hodler.Application.Users.Commands.UploadAvatar;
using Hodler.Application.Users.Queries.GetProfile;
using Hodler.Application.Users.Queries.UserAccountSettings;
using Hodler.Contracts.Users;
using Hodler.Contracts.Users.AddApiKey;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Hodler.Domain.Users.Services;
using Mapster;
using MediatR;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.ApiService.Users;

/// <summary>
/// A controller responsible for managing user-specific settings.
/// </summary>
public class UserSettingsController(IMediator mediator) : ApiController
{
    /// <summary>
    /// Adds a new API key for the user.
    /// </summary>
    /// <param name="addApiKeyRequestContract">The request data containing the API key name, API key value, and optional secret key.</param>
    /// <param name="cancellationToken">Token to monitor for cancellation requests.</param>
    /// <returns>A task representing the result of the add API key operation. Returns an <see cref="IActionResult"/> indicating success or failure.</returns>
    [HttpPost("apiKey")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status500InternalServerError)]
    public async Task<IActionResult> AddApiKey(
        [FromBody] AddApiKeyRequestContract addApiKeyRequestContract,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var request = new AddApiKeyCommand(
                Enum.Parse<ApiKeyName>(addApiKeyRequestContract.ApiKeyName),
                addApiKeyRequestContract.ApiKeyValue,
                UserId,
                addApiKeyRequestContract.Secret
            );

            var success = await mediator.Send(request, cancellationToken);

            return Ok(success);
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Retrieves the user account settings.
    /// </summary>
    /// <param name="cancellationToken">Token to monitor for cancellation requests.</param>
    /// <returns>A task representing the action result of the operation. Returns an <see cref="IActionResult"/> with the user's account settings on success, or an error status on failure.</returns>
    [HttpGet("accountSettings")]
    [ProducesResponseType(typeof(AccountSettingsContract), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status500InternalServerError)]
    public async Task<IActionResult> GetUserAccountSettingsAsync(CancellationToken cancellationToken)
    {
        try
        {
            var request = new UserAccountSettingsQuery(UserId);
            var success = await mediator.Send(request, cancellationToken);
            var dto = success.Adapt<AccountSettingsContract>();

            return Ok(dto);

        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Retrieves the user's profile information.
    /// </summary>
    /// <param name="cancellationToken">Token to monitor for cancellation requests.</param>
    /// <returns>A task representing the action result of the operation. Returns the user's profile data on success.</returns>
    [HttpGet("profile")]
    [ProducesResponseType(typeof(ProfileResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status500InternalServerError)]
    public async Task<IActionResult> GetProfileAsync(CancellationToken cancellationToken)
    {
        try
        {
            var request = new ProfileQuery(UserId);
            var profile = await mediator.Send(request, cancellationToken);
            var dto = profile.Adapt<ProfileResponse>();

            return Ok(dto);
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Updates the user's profile information (display name).
    /// </summary>
    /// <param name="updateRequest">The request data containing the new display name.</param>
    /// <param name="cancellationToken">Token to monitor for cancellation requests.</param>
    /// <returns>A task representing the action result of the update operation.</returns>
    [HttpPut("profile")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status500InternalServerError)]
    public async Task<IActionResult> UpdateProfileAsync(
        [FromBody] UpdateProfileRequest updateRequest,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var displayName = string.IsNullOrWhiteSpace(updateRequest.DisplayName)
                ? null
                : new DisplayName(updateRequest.DisplayName);

            var command = new UpdateProfileCommand(UserId, displayName);
            await mediator.Send(command, cancellationToken);

            return Ok();
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Retrieves the user's avatar image.
    /// </summary>
    [HttpGet("avatar")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> GetAvatarAsync(CancellationToken cancellationToken)
    {
        try
        {
            var profile = await mediator.Send(new ProfileQuery(UserId), cancellationToken);

            if (profile.AvatarBlob is null || profile.AvatarBlob.Length == 0)
                return NotFound();

            return File(profile.AvatarBlob, profile.AvatarContentType ?? "image/png");
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Changes the user's password.
    /// </summary>
    /// <param name="changePasswordRequest">The request data containing the current and new password.</param>
    /// <param name="cancellationToken">Token to monitor for cancellation requests.</param>
    /// <returns>A task representing the action result of the password change operation.</returns>
    [HttpPost("changePassword")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status500InternalServerError)]
    public async Task<IActionResult> ChangePasswordAsync(
        [FromBody] ChangePasswordRequest changePasswordRequest,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var command = new ChangePasswordCommand(
                UserId,
                new UserPassword(changePasswordRequest.CurrentPassword),
                new UserPassword(changePasswordRequest.NewPassword)
            );
            await mediator.Send(command, cancellationToken);

            return Ok();
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    /// <summary>
    /// Uploads a new avatar image for the user.
    /// </summary>
    /// <param name="avatar">The image file to use as the avatar.</param>
    /// <param name="cancellationToken">Token to monitor for cancellation requests.</param>
    /// <returns>The updated profile.</returns>
    [HttpPost("avatar")]
    [Consumes("multipart/form-data")]
    [ProducesResponseType(typeof(ProfileResponse), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status500InternalServerError)]
    public async Task<IActionResult> UploadAvatarAsync(
        IFormFile? avatar,
        CancellationToken cancellationToken
    )
    {
        try
        {
            if (avatar is null || avatar.Length == 0)
                return BadRequest("No file uploaded.");

            using var avatarImage = new AvatarImage(avatar.OpenReadStream(), avatar.FileName);
            var profile = await mediator.Send(new UploadAvatarCommand(UserId, avatarImage), cancellationToken);
            var dto = profile.Adapt<ProfileResponse>();

            return Ok(dto);
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    [HttpPut("theme")]
    public async Task<IActionResult> UpdateThemeAsync(
        [FromBody] UpdateThemeRequest request,
        CancellationToken cancellationToken)
    {
        try
        {
            await using var scope = HttpContext.RequestServices
                .GetRequiredService<IServiceScopeFactory>().CreateAsyncScope();
            var queryService = scope.ServiceProvider
                .GetRequiredService<IUserSettingsQueryService>();
            var userRepo = scope.ServiceProvider
                .GetRequiredService<IUserRepository>();

            var user = await queryService.GetUserAsync(UserId, cancellationToken);
            var theme = Enum.Parse<AppTheme>(request.Theme);
            user.UpdateUserSettings(
                user.UserSettings.WithTheme(theme));
            await userRepo.StoreAsync(user, cancellationToken);

            return Ok();
        }
        catch (Exception e) { return HandleException(e); }
    }

    [HttpPut("language")]
    public async Task<IActionResult> UpdateLanguageAsync(
        [FromBody] UpdateLanguageRequest request,
        CancellationToken cancellationToken)
    {
        try
        {
            await using var scope = HttpContext.RequestServices
                .GetRequiredService<IServiceScopeFactory>().CreateAsyncScope();
            var queryService = scope.ServiceProvider
                .GetRequiredService<IUserSettingsQueryService>();
            var userRepo = scope.ServiceProvider
                .GetRequiredService<IUserRepository>();

            var user = await queryService.GetUserAsync(UserId, cancellationToken);
            user.UpdateUserSettings(
                user.UserSettings.WithLanguage(request.Language ?? "en"));
            await userRepo.StoreAsync(user, cancellationToken);

            return Ok();
        }
        catch (Exception e) { return HandleException(e); }
    }

    public class UpdateThemeRequest { public string Theme { get; set; } = ""; }
    public class UpdateLanguageRequest { public string? Language { get; set; } }
}
