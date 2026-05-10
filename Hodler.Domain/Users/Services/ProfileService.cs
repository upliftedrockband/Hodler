using System.Net.Mime;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;

namespace Hodler.Domain.Users.Services;

public class ProfileService : IProfileService
{
    private readonly IUserRepository _userRepository;
    private readonly IUserAuthRepository _userAuthRepository;

    public ProfileService(IUserRepository userRepository, IUserAuthRepository userAuthRepository)
    {
        _userRepository = userRepository;
        _userAuthRepository = userAuthRepository;
    }

    public async Task<UserProfile> GetProfileAsync(
        UserId userId,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(userId);

        var user = await _userRepository.FindByAsync(userId, cancellationToken);
        if (user is null)
            throw new InvalidOperationException($"User with id {userId} not found.");

        var authData = await _userAuthRepository.FindByIdAsync(userId.Value.ToString(), cancellationToken);
        if (authData is null)
            throw new InvalidOperationException($"User auth data not found for id {userId}.");

        return new UserProfile(
            userId,
            new Email(authData.Email),
            user.DisplayName,
            user.UserSettings.AvatarBlob,
            user.UserSettings.AvatarContentType
        );
    }

    public async Task ModifyDisplayNameAsync(
        UserId userId,
        DisplayName displayName,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(userId);
        ArgumentNullException.ThrowIfNull(displayName);

        var user = await _userRepository.FindByAsync(userId, cancellationToken);
        if (user is null)
            throw new InvalidOperationException($"User with id {userId} not found.");

        user.UpdateDisplayName(displayName);
        await _userRepository.StoreAsync(user, cancellationToken);
    }

    public async Task SetAvatarAsync(
        UserId userId,
        byte[]? blob,
        string? contentType,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(userId);
        
        var user = await _userRepository.FindByAsync(userId, cancellationToken);
        if (user is null)
            throw new InvalidOperationException($"User with id {userId} not found.");

        user.SetAvatar(blob, contentType);
        await _userRepository.StoreAsync(user, cancellationToken);
    }
}
