using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;

namespace Hodler.ApiService.Services;

public class AvatarStorageService : IAvatarStorage
{
    private readonly IWebHostEnvironment _webHostEnvironment;

    public AvatarStorageService(IWebHostEnvironment webHostEnvironment)
    {
        _webHostEnvironment = webHostEnvironment;
    }

    public async Task<string> SaveAvatarAsync(AvatarImage avatar, UserId userId, CancellationToken cancellationToken = default)
    {
        var uploadsFolder = GetUploadsFolder();
        Directory.CreateDirectory(uploadsFolder);

        var fileName = $"{userId.Value}{avatar.Extension}";
        var filePath = Path.Combine(uploadsFolder, fileName);

        await using var fileStream = new FileStream(filePath, FileMode.Create);
        await avatar.Content.CopyToAsync(fileStream, cancellationToken);

        return $"/uploads/avatars/{fileName}";
    }

    public Task DeleteAvatarAsync(string avatarUrl, CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(avatarUrl) || !avatarUrl.StartsWith("/uploads/avatars/", StringComparison.OrdinalIgnoreCase))
            return Task.CompletedTask;

        var fileName = Path.GetFileName(avatarUrl);
        if (string.IsNullOrWhiteSpace(fileName))
            return Task.CompletedTask;

        var uploadsFolder = GetUploadsFolder();
        var uploadsRoot = Path.GetFullPath(uploadsFolder);
        if (!uploadsRoot.EndsWith(Path.DirectorySeparatorChar))
            uploadsRoot += Path.DirectorySeparatorChar;

        var filePath = Path.GetFullPath(Path.Combine(uploadsRoot, fileName));
        if (!filePath.StartsWith(uploadsRoot, StringComparison.OrdinalIgnoreCase))
            return Task.CompletedTask;

        try
        {
            if (File.Exists(filePath))
                File.Delete(filePath);
        }
        catch (IOException) { }
        catch (UnauthorizedAccessException) { }

        return Task.CompletedTask;
    }

    private string GetUploadsFolder()
    {
        var webRootPath = _webHostEnvironment.WebRootPath;
        if (string.IsNullOrWhiteSpace(webRootPath))
            throw new InvalidOperationException("Web root path is not configured.");

        return Path.Combine(webRootPath, "uploads", "avatars");
    }
}
