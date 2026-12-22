using Hodler.Application.Auth;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Hodler.Integration.Repositories.Users.Context;
using Mapster;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using User = Hodler.Integration.Repositories.Users.Entities.User;

namespace Hodler.Integration.Repositories.Users.Repositories;

internal class UserRepository : AggregateRootRepository<IUser>, IUserRepository, IUserAuthRepository, IUserRegistry
{
    // Arbitrary, stable key for the transaction-scoped advisory lock that serializes sign-ups.
    private const long RegistrationLockKey = 0x486F646C6572; // "Hodler"

    private readonly UserDbContext _dbContext;
    private readonly ILogger<UserRepository> _logger;
    private readonly UserManager<User> _userManager;
    private readonly IApiKeyEncryptionService _apiKeyEncryptionService;
    private readonly TwoFactorSettings _twoFactorSettings;

    public UserRepository(
        UserDbContext dbContext,
        IDomainEventDispatcher domainEventDispatcher,
        IQueuedDomainEventStore queuedDomainEventStore,
        ILogger<UserRepository> logger,
        UserManager<User> userManager,
        IApiKeyEncryptionService apiKeyEncryptionService,
        IOptions<TwoFactorSettings> twoFactorSettings
    ) : base(domainEventDispatcher, queuedDomainEventStore)
    {
        _dbContext = dbContext;
        _logger = logger;
        _userManager = userManager;
        _apiKeyEncryptionService = apiKeyEncryptionService;
        _twoFactorSettings = twoFactorSettings.Value;
    }

    public Task<bool> AnyUserExistsAsync(CancellationToken cancellationToken) =>
        _dbContext.Users.AnyAsync(cancellationToken);

    public async Task LockRegistrationAsync(CancellationToken cancellationToken)
    {
        // pg_advisory_xact_lock is released when the surrounding command transaction
        // commits or rolls back, so it never outlives the registration it protects.
        await _dbContext.Database.ExecuteSqlRawAsync(
            "SELECT pg_advisory_xact_lock({0})",
            [RegistrationLockKey],
            cancellationToken
        );
    }

    public async Task<AuthUserData> RegisterAsync(
        string email,
        string password,
        CancellationToken cancellationToken = default
    )
    {
        var user = new User
        {
            UserName = email,
            Email = email,
            CreatedAt = DateTimeOffset.UtcNow,
        };
        var result = await _userManager.CreateAsync(user, password);

        if (!result.Succeeded)
        {
            // Do not echo "email already taken" back to the caller: that turns
            // registration into an account oracle. Keep the detailed Identity
            // errors in the log for the operator instead.
            var duplicate = result.Errors.Any(error =>
                error.Code is "DuplicateEmail" or "DuplicateUserName");

            if (duplicate)
            {
                _logger.LogInformation(
                    message: "Registration rejected because the address is already in use.");
                throw new RegistrationException(
                    ["Unable to create an account with these details."]);
            }

            throw new RegistrationException(result.Errors.Select(e => e.Description));
        }

        return new AuthUserData(user.Id, user.Email!, user.DisplayName, user.RefreshTokenHash, user.RefreshTokenExpiry, user.MustChangePassword);
    }

    public async Task<AuthUserData?> ValidateCredentialsAsync(
        string email,
        string password,
        CancellationToken cancellationToken = default
    )
    {
        var user = await _userManager.FindByEmailAsync(email);
        if (user is null)
        {
            // Spend the same password-hash work on an unknown address as on a
            // known one, so response time does not reveal whether it exists.
            _userManager.PasswordHasher.VerifyHashedPassword(
                new User(),
                DummyPasswordHash.Value,
                password
            );
            return null;
        }

        return await _userManager.CheckPasswordAsync(user, password)
            ? new AuthUserData(user.Id, user.Email!, user.DisplayName, user.RefreshTokenHash, user.RefreshTokenExpiry, user.MustChangePassword)
            : null;
    }

    public async Task<bool> CheckPasswordAsync(
        string userId,
        string password,
        CancellationToken cancellationToken = default
    )
    {
        var user = await _userManager.FindByIdAsync(userId);
        if (user is null)
        {
            // Same work for an unknown id as for a known one.
            _userManager.PasswordHasher.VerifyHashedPassword(new User(), DummyPasswordHash.Value, password);
            return false;
        }

        return await _userManager.CheckPasswordAsync(user, password);
    }

    public async Task<bool> VerifySecondFactorAsync(
        string userId,
        string code,
        CancellationToken cancellationToken = default
    )
    {
        cancellationToken.ThrowIfCancellationRequested();
        var user = await GetUserOrThrowAsync(userId);
        return await VerifyAnyCodeAsync(user, code);
    }

    public async Task<bool> AnyAdministratorExistsAsync(CancellationToken cancellationToken)
    {
        cancellationToken.ThrowIfCancellationRequested();
        var admins = await _userManager.GetUsersInRoleAsync(UserRole.Admin);
        return admins.Any();
    }

    public async Task MakeAdministratorAsync(string userId, CancellationToken cancellationToken)
    {
        cancellationToken.ThrowIfCancellationRequested();
        var user = await GetUserOrThrowAsync(userId);

        if (!await _userManager.IsInRoleAsync(user, UserRole.Admin))
        {
            var result = await _userManager.AddToRoleAsync(user, UserRole.Admin);
            if (!result.Succeeded)
                throw new InvalidOperationException("Could not assign the administrator role.");
        }
    }

    // Generated once per process with the same hasher/options Identity uses for
    // real passwords, then only ever verified. Never corresponds to a real user.
    private static readonly Lazy<string> DummyPasswordHash = new(() =>
        new PasswordHasher<User>().HashPassword(
            new User(),
            "Hodler-Dummy-Password-For-Timing-1!"
        ));

    public async Task<AuthUserData?> FindByIdAsync(
        string userId,
        CancellationToken cancellationToken = default
    )
    {
        var user = await _userManager.FindByIdAsync(userId);
        return user is null
            ? null
            : new AuthUserData(user.Id, user.Email!, user.DisplayName, user.RefreshTokenHash, user.RefreshTokenExpiry);
    }

    public async Task<IReadOnlyCollection<string>> GetRolesAsync(
        string userId,
        CancellationToken cancellationToken = default
    )
    {
        var user = await _userManager.FindByIdAsync(userId);
        if (user is null)
            return [];

        return (await _userManager.GetRolesAsync(user)).AsReadOnly();
    }

    public async Task UpdateRefreshTokenAsync(
        string userId,
        string? tokenHash,
        DateTimeOffset? expiry,
        CancellationToken cancellationToken = default
    )
    {
        var user = await _userManager.FindByIdAsync(userId);
        if (user is null)
            return;

        user.RefreshTokenHash = tokenHash;
        user.RefreshTokenExpiry = expiry;

        var result = await _userManager.UpdateAsync(user);
        if (!result.Succeeded)
        {
            var errors = string.Join(separator: ", ", result.Errors.Select(e => e.Description));
            _logger.LogError(message: "Failed to update refresh token for user {UserId}: {Errors}", userId, errors);
            throw new InvalidOperationException($"Failed to update refresh token: {errors}");
        }
    }

    public async Task ChangePasswordAsync(
        string userId,
        string currentPassword,
        string newPassword,
        CancellationToken cancellationToken = default
    )
    {
        cancellationToken.ThrowIfCancellationRequested();

        var user = await _userManager.FindByIdAsync(userId);
        if (user is null)
            throw new AuthenticationException("User not found.");

        var result = await _userManager.ChangePasswordAsync(user, currentPassword, newPassword);
        if (!result.Succeeded)
            throw new AuthenticationException(
                string.Join(", ", result.Errors.Select(e => e.Description)));
    }

    public async Task<TwoFactorState> GetTwoFactorStateAsync(
        string userId,
        CancellationToken cancellationToken = default
    )
    {
        cancellationToken.ThrowIfCancellationRequested();
        var user = await GetUserOrThrowAsync(userId);
        var enabled = await _userManager.GetTwoFactorEnabledAsync(user);
        var remaining = await _userManager.CountRecoveryCodesAsync(user);
        return new TwoFactorState(enabled, remaining);
    }

    public async Task<TotpSetup> BeginTotpSetupAsync(
        string userId,
        CancellationToken cancellationToken = default
    )
    {
        cancellationToken.ThrowIfCancellationRequested();
        var user = await GetUserOrThrowAsync(userId);

        if (await _userManager.GetTwoFactorEnabledAsync(user))
            throw new AuthenticationException("Two-factor authentication is already enabled.");

        var key = await _userManager.GetAuthenticatorKeyAsync(user);
        if (string.IsNullOrEmpty(key))
        {
            var reset = await _userManager.ResetAuthenticatorKeyAsync(user);
            if (!reset.Succeeded)
                throw new AuthenticationException("Unable to create an authenticator key.");

            key = await _userManager.GetAuthenticatorKeyAsync(user);
        }

        if (string.IsNullOrEmpty(key))
            throw new AuthenticationException("Unable to create an authenticator key.");

        var issuer = _twoFactorSettings.Issuer;
        var account = user.Email ?? user.UserName ?? "user";
        var uri =
            $"otpauth://totp/{Uri.EscapeDataString(issuer)}:{Uri.EscapeDataString(account)}" +
            $"?secret={key}&issuer={Uri.EscapeDataString(issuer)}&algorithm=SHA1&digits=6&period=30";

        return new TotpSetup(key, uri);
    }

    public async Task<IReadOnlyCollection<string>> EnableTotpAsync(
        string userId,
        string code,
        CancellationToken cancellationToken = default
    )
    {
        cancellationToken.ThrowIfCancellationRequested();
        var user = await GetUserOrThrowAsync(userId);

        if (await _userManager.GetTwoFactorEnabledAsync(user))
            throw new AuthenticationException("Two-factor authentication is already enabled.");

        if (!await VerifyTotpCoreAsync(user, code))
            throw new AuthenticationException("Invalid verification code.");

        var recoveryCodes = await _userManager.GenerateNewTwoFactorRecoveryCodesAsync(
            user,
            _twoFactorSettings.RecoveryCodeCount
        );

        if (recoveryCodes is null)
            throw new AuthenticationException("Unable to generate recovery codes.");

        var enabled = await _userManager.SetTwoFactorEnabledAsync(user, true);
        if (!enabled.Succeeded)
            throw new AuthenticationException("Unable to enable two-factor authentication.");

        await UpdateRefreshTokenAsync(userId, null, null, cancellationToken);
        return recoveryCodes.ToList();
    }

    public async Task DisableTwoFactorAsync(
        string userId,
        string password,
        string code,
        CancellationToken cancellationToken = default
    )
    {
        cancellationToken.ThrowIfCancellationRequested();
        var user = await GetUserOrThrowAsync(userId);

        if (!await _userManager.CheckPasswordAsync(user, password))
            throw new AuthenticationException("Invalid password.");

        if (!await VerifyAnyCodeAsync(user, code))
            throw new AuthenticationException("Invalid verification code.");

        var disabled = await _userManager.SetTwoFactorEnabledAsync(user, false);
        if (!disabled.Succeeded)
            throw new AuthenticationException("Unable to disable two-factor authentication.");

        var reset = await _userManager.ResetAuthenticatorKeyAsync(user);
        if (!reset.Succeeded)
            throw new AuthenticationException("Unable to reset the authenticator key.");

        await UpdateRefreshTokenAsync(userId, null, null, cancellationToken);
    }

    public async Task<IReadOnlyCollection<string>> RegenerateRecoveryCodesAsync(
        string userId,
        string code,
        CancellationToken cancellationToken = default
    )
    {
        cancellationToken.ThrowIfCancellationRequested();
        var user = await GetUserOrThrowAsync(userId);

        if (!await VerifyAnyCodeAsync(user, code))
            throw new AuthenticationException("Invalid verification code.");

        var recoveryCodes = await _userManager.GenerateNewTwoFactorRecoveryCodesAsync(
            user,
            _twoFactorSettings.RecoveryCodeCount
        );

        if (recoveryCodes is null)
            throw new AuthenticationException("Unable to generate recovery codes.");

        await UpdateRefreshTokenAsync(userId, null, null, cancellationToken);
        return recoveryCodes.ToList();
    }

    public async Task<bool> VerifyTotpAsync(
        string userId,
        string code,
        CancellationToken cancellationToken = default
    )
    {
        cancellationToken.ThrowIfCancellationRequested();
        var user = await GetUserOrThrowAsync(userId);
        return await VerifyTotpCoreAsync(user, code);
    }

    public async Task<bool> RedeemRecoveryCodeAsync(
        string userId,
        string code,
        CancellationToken cancellationToken = default
    )
    {
        cancellationToken.ThrowIfCancellationRequested();
        var user = await GetUserOrThrowAsync(userId);
        var result = await _userManager.RedeemTwoFactorRecoveryCodeAsync(user, NormalizeCode(code));
        return result.Succeeded;
    }

    private async Task<User> GetUserOrThrowAsync(string userId)
    {
        var user = await _userManager.FindByIdAsync(userId);
        if (user is null)
            throw new AuthenticationException("User not found.");

        return user;
    }

    private async Task<bool> VerifyTotpCoreAsync(User user, string code) =>
        await _userManager.VerifyTwoFactorTokenAsync(
            user,
            TokenOptions.DefaultAuthenticatorProvider,
            NormalizeCode(code)
        );

    private async Task<bool> VerifyAnyCodeAsync(User user, string code)
    {
        if (await VerifyTotpCoreAsync(user, code))
            return true;

        var recovery = await _userManager.RedeemTwoFactorRecoveryCodeAsync(
            user,
            NormalizeCode(code)
        );
        return recovery.Succeeded;
    }

    private static string NormalizeCode(string code) =>
        code.Trim().Replace(" ", string.Empty, StringComparison.Ordinal);

    public async Task<IUser?> FindByAsync(
        UserId userId,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(userId);

        var entity = await IncludeAggregate()
            .Where(x => x.Id == userId.Value.ToString())
            .FirstOrDefaultAsync(cancellationToken);

        if (entity is null)
            return null;

        // IncludeAggregate is AsNoTracking, so decrypting in place cannot leak
        // plaintext back to the database. Legacy plaintext rows pass through.
        // A credential written with a previous encryption secret cannot be
        // authenticated any more; drop just that credential so unrelated
        // requests (account settings, theme, language) keep working. The
        // exchange then reports a missing key and the user can reconnect it.
        foreach (var apiKey in entity.ApiKeys.ToList())
        {
            var readable = _apiKeyEncryptionService.TryDecrypt(apiKey.Value, out var value);
            string? secret = null;
            string? passphrase = null;

            if (readable && !string.IsNullOrWhiteSpace(apiKey.Secret))
                readable = _apiKeyEncryptionService.TryDecrypt(apiKey.Secret, out secret);

            if (readable && !string.IsNullOrWhiteSpace(apiKey.Passphrase))
                readable = _apiKeyEncryptionService.TryDecrypt(apiKey.Passphrase, out passphrase);

            if (!readable)
            {
                _logger.LogWarning(
                    "Stored API key {ApiKeyName} for user {UserId} could not be decrypted and will be ignored. "
                    + "Set a stable Jwt__SecretKey (or ApiKeyEncryption__Key) and reconnect the exchange.",
                    apiKey.ApiKeyName,
                    userId.Value);
                entity.ApiKeys.Remove(apiKey);
                continue;
            }

            apiKey.Value = value;
            apiKey.Secret = secret;
            apiKey.Passphrase = passphrase;
        }

        return entity.Adapt<User, IUser>();
    }

    protected override async Task SaveChangesAsync(IUser aggregateRoot, CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(aggregateRoot);

        cancellationToken.ThrowIfCancellationRequested();

        if (_dbContext.Database.CurrentTransaction is null)
            _logger.LogWarning(
                "Storing user {UserId} without an active database transaction.",
                aggregateRoot.Id
            );

        try
        {
            var existingEntity = await _dbContext.Users
                .Include(x => x.UserSettings)
                .Include(x => x.ApiKeys)
                .FirstOrDefaultAsync(t => t.Id == aggregateRoot.Id.Value.ToString(), cancellationToken);

            var newEntity = aggregateRoot.Adapt<IUser, User>();
            if (existingEntity is null)
            {
                await _dbContext.AddAsync(newEntity, cancellationToken);
            }
            else
            {
                existingEntity.DisplayName = aggregateRoot.DisplayName;
                _dbContext.Entry(existingEntity).Property(x => x.DisplayName).IsModified = true;
            }

            await ChangeUserSettings(aggregateRoot, newEntity, cancellationToken);
            await ChangeUserApiKeys(aggregateRoot, newEntity, cancellationToken);

            await _dbContext.SaveChangesAsync(cancellationToken);
        }
        catch (Exception exception)
        {
            _logger.LogError(
                "Error while storing user {UserId} ({ExceptionType}).",
                aggregateRoot.Id,
                exception.GetType().Name
            );
            throw;
        }
    }

    private async Task ChangeUserApiKeys(IUser aggregateRoot, User entity, CancellationToken cancellationToken)
    {
        var existingEntities = await _dbContext.ApiKeys
            .Where(x => x.UserId == entity.Id)
            .ToListAsync(cancellationToken);

        var newEntities = aggregateRoot.ApiKeys
            .Select(x => x.Adapt<ApiKey, Entities.ApiKey>());

        foreach (var newEntity in newEntities)
        {
            newEntity.Value = _apiKeyEncryptionService.Encrypt(newEntity.Value);

            if (!string.IsNullOrWhiteSpace(newEntity.Secret))
                newEntity.Secret = _apiKeyEncryptionService.Encrypt(newEntity.Secret);

            if (!string.IsNullOrWhiteSpace(newEntity.Passphrase))
                newEntity.Passphrase = _apiKeyEncryptionService.Encrypt(newEntity.Passphrase);

            var existingEntity = existingEntities
                .FirstOrDefault(x => x.ApiKeyId == newEntity.ApiKeyId);

            if (existingEntity is null)
            {
                newEntity.CreatedAt = DateTimeOffset.UtcNow;
                newEntity.CreatedBy = Guid.Parse(newEntity.UserId);
                await _dbContext.AddAsync(newEntity, cancellationToken);
                continue;
            }

            _dbContext.Entry(existingEntity).CurrentValues.SetValues(newEntity);
            _dbContext.Entry(existingEntity).State = EntityState.Modified;
        }
    }

    private async Task ChangeUserSettings(
        IUser aggregateRoot,
        User entity,
        CancellationToken cancellationToken
    )
    {
        var existingEntity = await _dbContext.UserSettings
            .FirstOrDefaultAsync(x => x.UserId == entity.Id, cancellationToken);

        var userSettings = aggregateRoot.UserSettings.Adapt<UserSettings, Entities.UserSettings>();

        if (existingEntity is null)
        {
            await _dbContext.AddAsync(userSettings, cancellationToken);
            return;
        }

        _dbContext.Entry(existingEntity).CurrentValues.SetValues(userSettings);
        _dbContext.Entry(existingEntity).State = EntityState.Modified;
    }

    private IQueryable<User> IncludeAggregate() =>
        _dbContext.Users
            .AsNoTracking()
            .AsSplitQuery()
            .Include(x => x.UserSettings)
            .Include(x => x.ApiKeys);
}
