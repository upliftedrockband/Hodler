using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Failures;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Hodler.Integration.Repositories.Portfolios.Context;
using Hodler.Integration.Repositories.Users.Context;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using User = Hodler.Integration.Repositories.Users.Entities.User;

namespace Hodler.Integration.Repositories.Users.Repositories;

internal sealed class UserAdministrationRepository(
    UserDbContext dbContext,
    PortfolioDbContext portfolioDbContext,
    UserManager<User> userManager,
    ILogger<UserAdministrationRepository> logger
) : IUserAdministrationRepository
{
    public async Task<IReadOnlyList<ManagedUser>> ListUsersAsync(CancellationToken cancellationToken)
    {
        var users = await dbContext.Users.AsNoTracking().OrderBy(user => user.CreatedAt).ToListAsync(cancellationToken);
        var admins = (await userManager.GetUsersInRoleAsync(UserRole.Admin)).Select(user => user.Id).ToHashSet();

        return users
            .Select(user => new ManagedUser(
                user.Id,
                user.Email ?? string.Empty,
                user.DisplayName,
                admins.Contains(user.Id),
                user.MustChangePassword,
                user.TwoFactorEnabled,
                user.CreatedAt))
            .ToList();
    }

    public async Task<CreatedUser> CreateUserAsync(
        string email,
        string temporaryPassword,
        bool isAdmin,
        CancellationToken cancellationToken
    )
    {
        if (await userManager.FindByEmailAsync(email) is not null)
            throw DomainException.CreateFrom(new UserAlreadyExistsFailure(email));

        var user = new User
        {
            UserName = email,
            Email = email,
            MustChangePassword = true,
            CreatedAt = DateTimeOffset.UtcNow,
        };

        EnsureSucceeded(await userManager.CreateAsync(user, temporaryPassword));

        if (isAdmin)
            EnsureSucceeded(await userManager.AddToRoleAsync(user, UserRole.Admin));

        return new CreatedUser(user.Id, user.Email!, temporaryPassword);
    }

    public async Task<ManagedUser> ResetPasswordAsync(
        string userId,
        string temporaryPassword,
        CancellationToken cancellationToken
    )
    {
        var user = await GetUserOrThrowAsync(userId);
        await ReplacePasswordAsync(user, temporaryPassword);
        return await ToManagedUserAsync(user);
    }

    public async Task<ManagedUser> SetAdministratorAsync(
        string userId,
        bool isAdmin,
        CancellationToken cancellationToken
    )
    {
        var user = await GetUserOrThrowAsync(userId);
        var isCurrentlyAdmin = await userManager.IsInRoleAsync(user, UserRole.Admin);

        if (isCurrentlyAdmin == isAdmin)
            return await ToManagedUserAsync(user);

        if (!isAdmin && !await AnotherAdministratorExistsAsync(user))
            throw DomainException.CreateFrom(new LastAdministratorFailure());

        EnsureSucceeded(
            isAdmin
                ? await userManager.AddToRoleAsync(user, UserRole.Admin)
                : await userManager.RemoveFromRoleAsync(user, UserRole.Admin)
        );

        return await ToManagedUserAsync(user);
    }

    public async Task<ManagedUser> CompletePasswordChangeAsync(
        string userId,
        string newPassword,
        CancellationToken cancellationToken
    )
    {
        var user = await GetUserOrThrowAsync(userId);
        await ReplacePasswordAsync(user, newPassword);
        return await ToManagedUserAsync(user);
    }

    public async Task EnsureAdministratorAsync(string? bootstrapAdminEmail, CancellationToken cancellationToken)
    {
        if (!await dbContext.Roles.AnyAsync(role => role.Name == UserRole.Admin, cancellationToken))
        {
            await dbContext.Roles.AddAsync(
                new IdentityRole(UserRole.Admin) { NormalizedName = UserRole.Admin.ToUpperInvariant() },
                cancellationToken);
            await dbContext.SaveChangesAsync(cancellationToken);
        }

        if ((await userManager.GetUsersInRoleAsync(UserRole.Admin)).Count > 0)
            return;

        await BackfillCreatedAtAsync(cancellationToken);

        var now = DateTimeOffset.UtcNow;
        var activeUsers = await dbContext.Users
            .Where(user => user.LockoutEnd == null || user.LockoutEnd <= now)
            .OrderBy(user => user.CreatedAt)
            .ThenBy(user => user.Id)
            .ToListAsync(cancellationToken);

        if (activeUsers.Count == 0)
            return;

        var chosen = string.IsNullOrWhiteSpace(bootstrapAdminEmail)
            ? activeUsers[0]
            : activeUsers.FirstOrDefault(user => string.Equals(user.Email, bootstrapAdminEmail, StringComparison.OrdinalIgnoreCase));

        if (chosen is null)
        {
            logger.LogWarning(
                "Bootstrap: no active account matches the configured administrator email; promoting the oldest active account instead.");
            chosen = activeUsers[0];
        }

        // Add directly to the join table: the user was loaded by this context and role
        // assignment here runs before the host starts serving requests.
        var adminRole = await dbContext.Roles.FirstAsync(role => role.Name == UserRole.Admin, cancellationToken);
        if (!await dbContext.UserRoles.AnyAsync(link => link.UserId == chosen.Id && link.RoleId == adminRole.Id, cancellationToken))
        {
            await dbContext.UserRoles.AddAsync(new IdentityUserRole<string> { UserId = chosen.Id, RoleId = adminRole.Id }, cancellationToken);
            await dbContext.SaveChangesAsync(cancellationToken);
        }

        logger.LogInformation("Bootstrap: promoted an existing account to administrator.");
    }

    private async Task BackfillCreatedAtAsync(CancellationToken cancellationToken)
    {
        var missing = await dbContext.Users
            .Where(user => user.CreatedAt == null)
            .ToListAsync(cancellationToken);

        if (missing.Count == 0)
            return;

        // Accounts created before CreatedAt existed are dated by their first portfolio.
        var portfolioDates = await portfolioDbContext.Portfolios
            .GroupBy(portfolio => portfolio.UserId)
            .Select(group => new { UserId = group.Key, First = group.Min(portfolio => portfolio.CreatedAt) })
            .ToListAsync(cancellationToken);
        var byUser = portfolioDates.ToDictionary(entry => entry.UserId, entry => entry.First);
        var now = DateTimeOffset.UtcNow;

        foreach (var user in missing)
            user.CreatedAt = byUser.TryGetValue(user.Id, out var first) && first != default ? first : now;

        await dbContext.SaveChangesAsync(cancellationToken);
    }

    private async Task<bool> AnotherAdministratorExistsAsync(User user)
    {
        var admins = await userManager.GetUsersInRoleAsync(UserRole.Admin);
        return admins.Any(admin => admin.Id != user.Id);
    }

    private async Task<User> GetUserOrThrowAsync(string userId)
    {
        var user = await userManager.FindByIdAsync(userId);

        if (user is null)
            throw DomainException.CreateFrom(new UserDoesNotExistFailure(userId));

        return user;
    }

    private async Task ReplacePasswordAsync(User user, string newPassword)
    {
        var token = await userManager.GeneratePasswordResetTokenAsync(user);
        var result = await userManager.ResetPasswordAsync(user, token, newPassword);

        if (!result.Succeeded)
            throw new RegistrationException(result.Errors.Select(error => error.Description));

        user.MustChangePassword = false;
        if (user.Email is not null && user.UserName != user.Email)
            user.UserName = user.Email;

        // Replacing the password ends every existing session.
        user.RefreshTokenHash = null;
        user.RefreshTokenExpiry = null;
        await dbContext.SaveChangesAsync();
    }

    private static void EnsureSucceeded(IdentityResult result)
    {
        if (result.Succeeded)
            return;

        // Identity's password errors are user-facing; other errors are not expected here.
        throw new RegistrationException(result.Errors.Select(error => error.Description));
    }

    private async Task<ManagedUser> ToManagedUserAsync(User user) => new(
        user.Id,
        user.Email ?? string.Empty,
        user.DisplayName,
        await userManager.IsInRoleAsync(user, UserRole.Admin),
        user.MustChangePassword,
        user.TwoFactorEnabled,
        user.CreatedAt
    );
}
