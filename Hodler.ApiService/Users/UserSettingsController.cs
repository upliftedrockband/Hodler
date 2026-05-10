using Hodler.Application.Users.Commands.AddApiKey;
using Hodler.Application.Users.Commands.ChangePassword;
using Hodler.Application.Users.Commands.UpdateAvatarUrl;
using Hodler.Application.Users.Commands.UpdateProfile;
using Hodler.Application.Users.Queries.GetProfile;
using Hodler.Application.Users.Queries.UserAccountSettings;
using Hodler.Contracts.Users;
using Hodler.Contracts.Users.AddApiKey;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Users.Models;
using Mapster;
using MediatR;
using Microsoft.AspNetCore.Mvc;

namespace Hodler.ApiService.Users;

/// <summary>
/// A controller responsible for managing user-specific settings.
/// </summary>
public class UserSettingsController(IMediator mediator, IWebHostEnvironment webHostEnvironment) : ApiController
{
    private const long MaxAvatarSizeBytes = 5 * 1024 * 1024;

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
            var command = new UpdateProfileCommand(UserId, updateRequest.DisplayName);
            await mediator.Send(command, cancellationToken);

            return Ok();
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
    /// <returns>The URL of the uploaded avatar image.</returns>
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
            // TODO: Refactor: validation belongs in application layer. UserProfile model should have strongly typed properties which then will be used in command as well.

            if (avatar is null || avatar.Length == 0)
                return BadRequest("No file uploaded.");

            if (avatar.Length > MaxAvatarSizeBytes)
                return BadRequest("File is too large. Maximum size is 5 MB.");

            if (!IsImageFile(avatar.FileName))
                return BadRequest("Invalid file type. Only image files are allowed.");

            if (!await IsValidImageContentAsync(avatar, cancellationToken))
                return BadRequest("Invalid image content.");

            var webRootPath = webHostEnvironment.WebRootPath;
            if (string.IsNullOrWhiteSpace(webRootPath))
                throw new InvalidOperationException("Web root path is not configured.");

            var uploadsFolder = Path.Combine(webRootPath, "uploads", "avatars");
            Directory.CreateDirectory(uploadsFolder);

            var currentProfile = await mediator.Send(new ProfileQuery(UserId), cancellationToken);
            DeleteExistingAvatarFile(currentProfile.AvatarUrl, uploadsFolder);

            var fileExtension = Path.GetExtension(avatar.FileName);
            var fileName = $"{UserId.Value}{fileExtension}";
            var filePath = Path.Combine(uploadsFolder, fileName);

            await using var stream = new FileStream(filePath, FileMode.Create);
            await avatar.CopyToAsync(stream, cancellationToken);

            var avatarUrl = $"/uploads/avatars/{fileName}";

            // TODO: Instead of Command + Query, the UpdateAvatarUrlCommand should just return updated Profile.
            await mediator.Send(new UpdateAvatarUrlCommand(UserId, avatarUrl), cancellationToken);
            var profile = await mediator.Send(new ProfileQuery(UserId), cancellationToken);
            var dto = profile.Adapt<ProfileResponse>();

            return Ok(dto);
        }
        catch (Exception e)
        {
            return HandleException(e);
        }
    }

    private static bool IsImageFile(string fileName)
    {
        var allowedExtensions = new[] { ".jpg", ".jpeg", ".png", ".gif", ".webp" };
        var extension = Path.GetExtension(fileName)?.ToLowerInvariant();
        return allowedExtensions.Contains(extension);
    }

    private static async Task<bool> IsValidImageContentAsync(IFormFile file, CancellationToken cancellationToken)
    {
        var extension = Path.GetExtension(file.FileName)?.ToLowerInvariant();

        await using var stream = file.OpenReadStream();
        var header = new byte[12];
        var bytesRead = await stream.ReadAsync(header.AsMemory(0, header.Length), cancellationToken);

        return extension switch
        {
            ".jpg" or ".jpeg" => bytesRead >= 3 && header[0] == 0xFF && header[1] == 0xD8 && header[2] == 0xFF,
            ".png" => bytesRead >= 8
                && header[0] == 0x89
                && header[1] == 0x50
                && header[2] == 0x4E
                && header[3] == 0x47
                && header[4] == 0x0D
                && header[5] == 0x0A
                && header[6] == 0x1A
                && header[7] == 0x0A,
            ".gif" => bytesRead >= 6
                && header[0] == 0x47
                && header[1] == 0x49
                && header[2] == 0x46
                && header[3] == 0x38
                && (header[4] == 0x37 || header[4] == 0x39)
                && header[5] == 0x61,
            ".webp" => bytesRead >= 12
                && header[0] == 0x52
                && header[1] == 0x49
                && header[2] == 0x46
                && header[3] == 0x46
                && header[8] == 0x57
                && header[9] == 0x45
                && header[10] == 0x42
                && header[11] == 0x50,
            _ => false
        };
    }

    private static void DeleteExistingAvatarFile(string? avatarUrl, string uploadsFolder)
    {
        if (string.IsNullOrWhiteSpace(avatarUrl) || !avatarUrl.StartsWith("/uploads/avatars/", StringComparison.OrdinalIgnoreCase))
            return;

        var existingFileName = Path.GetFileName(avatarUrl);
        if (string.IsNullOrWhiteSpace(existingFileName))
            return;

        var uploadsFolderPath = Path.GetFullPath(uploadsFolder);
        var existingFilePath = Path.GetFullPath(Path.Combine(uploadsFolderPath, existingFileName));
        var uploadsRoot = uploadsFolderPath.EndsWith(Path.DirectorySeparatorChar)
            ? uploadsFolderPath
            : uploadsFolderPath + Path.DirectorySeparatorChar;
        if (!existingFilePath.StartsWith(uploadsRoot, StringComparison.OrdinalIgnoreCase))
            return;

        try
        {
            if (System.IO.File.Exists(existingFilePath))
                System.IO.File.Delete(existingFilePath);
        }
        catch (IOException)
        {
        }
        catch (UnauthorizedAccessException)
        {
        }
    }
}
