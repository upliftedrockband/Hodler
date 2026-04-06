using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Hodler.Integration.Repositories.Users.Entities;
using Microsoft.AspNetCore.Identity;
using IdentityUser = Hodler.Integration.Repositories.Users.Entities.User;

namespace Hodler.Integration.Repositories.Users.Repositories;

internal class UserAuthRepository(UserManager<IdentityUser> userManager) : IUserAuthRepository
{
    public async Task<AuthUserData> RegisterAsync(
        string email,
        string password,
        CancellationToken cancellationToken
    )
    {
        var user = new IdentityUser { UserName = email, Email = email };

        var result = await userManager.CreateAsync(user, password);

        if (!result.Succeeded)
            throw new RegistrationException(result.Errors.Select(e => e.Description));

        return ToAuthUserData(user);
    }

    public async Task<AuthUserData?> ValidateCredentialsAsync(
        string email,
        string password,
        CancellationToken cancellationToken
    )
    {
        var user = await userManager.FindByEmailAsync(email);

        if (user is null)
            return null;

        return await userManager.CheckPasswordAsync(user, password)
            ? ToAuthUserData(user)
            : null;
    }

    public async Task<AuthUserData?> FindByIdAsync(
        string userId,
        CancellationToken cancellationToken
    )
    {
        var user = await userManager.FindByIdAsync(userId);
        return user is null ? null : ToAuthUserData(user);
    }

    public async Task<IReadOnlyCollection<string>> GetRolesAsync(
        string userId,
        CancellationToken cancellationToken
    )
    {
        var user = await userManager.FindByIdAsync(userId);
        if (user is null)
            return [];

        return (await userManager.GetRolesAsync(user)).AsReadOnly();
    }

    public async Task UpdateRefreshTokenAsync(
        string userId,
        string? tokenHash,
        DateTimeOffset? expiry,
        CancellationToken cancellationToken
    )
    {
        var user = await userManager.FindByIdAsync(userId);
        if (user is null)
            return;

        user.RefreshTokenHash = tokenHash;
        user.RefreshTokenExpiry = expiry;

        await userManager.UpdateAsync(user);
    }

    private static AuthUserData ToAuthUserData(IdentityUser user) =>
        new(user.Id, user.Email!, user.RefreshTokenHash, user.RefreshTokenExpiry);
}
