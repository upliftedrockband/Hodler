using System.Diagnostics;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Hodler.Integration.Repositories.Users.Context;
using Mapster;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using User = Hodler.Integration.Repositories.Users.Entities.User;

namespace Hodler.Integration.Repositories.Users.Repositories;

internal class UserRepository : AggregateRootRepository<IUser>, IUserRepository, IUserAuthRepository
{
    private readonly UserDbContext _dbContext;
    private readonly ILogger<UserRepository> _logger;
    private readonly UserManager<User> _userManager;
    private readonly IApiKeyEncryptionService _apiKeyEncryptionService;

    public UserRepository(
        UserDbContext dbContext,
        IDomainEventDispatcher domainEventDispatcher,
        IQueuedDomainEventStore queuedDomainEventStore,
        ILogger<UserRepository> logger,
        UserManager<User> userManager,
        IApiKeyEncryptionService apiKeyEncryptionService
    ) : base(domainEventDispatcher, queuedDomainEventStore)
    {
        _dbContext = dbContext;
        _logger = logger;
        _userManager = userManager;
        _apiKeyEncryptionService = apiKeyEncryptionService;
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
            Email = email
        };
        var result = await _userManager.CreateAsync(user, password);

        if (!result.Succeeded)
            throw new RegistrationException(result.Errors.Select(e => e.Description));

        return new AuthUserData(user.Id, user.Email!, user.DisplayName, user.RefreshTokenHash, user.RefreshTokenExpiry);
    }

    public async Task<AuthUserData?> ValidateCredentialsAsync(
        string email,
        string password,
        CancellationToken cancellationToken = default
    )
    {
        var user = await _userManager.FindByEmailAsync(email);
        if (user is null)
            return null;

        return await _userManager.CheckPasswordAsync(user, password)
            ? new AuthUserData(user.Id, user.Email!, user.DisplayName, user.RefreshTokenHash, user.RefreshTokenExpiry)
            : null;
    }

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
        foreach (var apiKey in entity.ApiKeys)
        {
            apiKey.Value = _apiKeyEncryptionService.Decrypt(apiKey.Value);

            if (!string.IsNullOrWhiteSpace(apiKey.Secret))
                apiKey.Secret = _apiKeyEncryptionService.Decrypt(apiKey.Secret);
        }

        return entity.Adapt<User, IUser>();
    }

    protected override async Task SaveChangesAsync(IUser aggregateRoot, CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(aggregateRoot);

        cancellationToken.ThrowIfCancellationRequested();

        if (_dbContext.Database.CurrentTransaction is null)
            _logger.LogWarning
            (
                $"No active database transaction found while storing user ({aggregateRoot.Id}). Stack Trace: {new StackTrace()}."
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
        catch (Exception e)
        {
            _logger.LogError(e,
                $"Error while storing user ({aggregateRoot.Id}). Stack Trace: {new StackTrace()}.");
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
