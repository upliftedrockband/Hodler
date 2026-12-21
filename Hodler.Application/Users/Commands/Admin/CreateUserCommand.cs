using System.Net.Mail;
using Hodler.Application.Shared.Commands;
using Hodler.Application.Users.Commands.DeleteAccount;
using Hodler.Application.Users.Services;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Ports;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Users.Failures;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Hodler.Domain.Users.Ports;
using MediatR;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.Admin;

/// <summary>Creates an account with a one-time temporary password (administrators only).</summary>
public sealed record CreateUserCommand(MailAddress Email, bool IsAdmin) : IRequest<CreatedUser>;

public class CreateUserCommandHandler(
    IUserAdministrationRepository administrationRepository,
    ITransactionService transactionService,
    ILogger<CreateUserCommandHandler> logger
) : CommandHandler<CreateUserCommand, CreatedUser>(transactionService, logger)
{
    protected override Task<CreatedUser> HandleCommandAsync(
        CreateUserCommand request,
        CancellationToken cancellationToken
    ) => administrationRepository.CreateUserAsync(
        request.Email.Address,
        TemporaryPasswordGenerator.Generate(),
        request.IsAdmin,
        cancellationToken
    );
}

/// <summary>Replaces a user's password with a new temporary one (administrators only).</summary>
/// <remarks>The actor is checked against the target in the handler: an administrator manages
/// their own password through the account settings, not here.</remarks>
public sealed record ResetUserPasswordCommand(string ActorUserId, string TargetUserId) : IRequest<string>;

internal static class AdminTargetGuard
{
    public static void EnsureNotSelf(string actorUserId, string targetUserId)
    {
        if (actorUserId == targetUserId)
            throw DomainException.CreateFrom(new SelfAdministrationFailure());
    }
}

public class ResetUserPasswordCommandHandler(
    IUserAdministrationRepository administrationRepository,
    ITransactionService transactionService,
    ILogger<ResetUserPasswordCommandHandler> logger
) : CommandHandler<ResetUserPasswordCommand, string>(transactionService, logger)
{
    protected override async Task<string> HandleCommandAsync(
        ResetUserPasswordCommand request,
        CancellationToken cancellationToken
    )
    {
        AdminTargetGuard.EnsureNotSelf(request.ActorUserId, request.TargetUserId);
        var temporaryPassword = TemporaryPasswordGenerator.Generate();
        await administrationRepository.ResetPasswordAsync(request.TargetUserId, temporaryPassword, cancellationToken);
        return temporaryPassword;
    }
}

/// <summary>Grants or revokes the administrator role (administrators only).</summary>
public sealed record SetUserAdministratorCommand(string ActorUserId, string TargetUserId, bool IsAdmin) : IRequest<ManagedUser>;

public class SetUserAdministratorCommandHandler(
    IUserAdministrationRepository administrationRepository,
    ITransactionService transactionService,
    ILogger<SetUserAdministratorCommandHandler> logger
) : CommandHandler<SetUserAdministratorCommand, ManagedUser>(transactionService, logger)
{
    protected override Task<ManagedUser> HandleCommandAsync(
        SetUserAdministratorCommand request,
        CancellationToken cancellationToken
    )
    {
        AdminTargetGuard.EnsureNotSelf(request.ActorUserId, request.TargetUserId);
        return administrationRepository.SetAdministratorAsync(request.TargetUserId, request.IsAdmin, cancellationToken);
    }
}

/// <summary>Deletes another account and all of its data (administrators only).</summary>
public sealed record DeleteUserByAdminCommand(string ActorUserId, string TargetUserId) : IRequest<bool>;

public class DeleteUserByAdminCommandHandler(
    IUserAuthRepository userAuthRepository,
    IUserAdministrationRepository administrationRepository,
    IUserDeletionService userDeletionService,
    ITransactionService transactionService,
    ILogger<DeleteUserByAdminCommandHandler> logger
) : CommandHandler<DeleteUserByAdminCommand, bool>(transactionService, logger)
{
    protected override Task<bool> HandleCommandAsync(
        DeleteUserByAdminCommand request,
        CancellationToken cancellationToken
    )
    {
        // Deleting one's own account goes through the self-service flow, which confirms the
        // password and second factor.
        AdminTargetGuard.EnsureNotSelf(request.ActorUserId, request.TargetUserId);
        return DeleteUserAccount.HandleAsync(
            request.TargetUserId,
            password: null,
            twoFactorCode: null,
            userAuthRepository,
            administrationRepository,
            userDeletionService,
            cancellationToken
        );
    }
}

/// <summary>Switches the optional news and fear-and-greed feeds on or off for the whole instance.</summary>
public sealed record SetMarketFeedsCommand(bool Enabled) : IRequest<bool>;

public class SetMarketFeedsCommandHandler(
    IMarketFeedSettingsStore settingsStore,
    MarketFeedsSwitch feedsSwitch,
    ITransactionService transactionService,
    ILogger<SetMarketFeedsCommandHandler> logger
) : CommandHandler<SetMarketFeedsCommand, bool>(transactionService, logger)
{
    protected override async Task<bool> HandleCommandAsync(
        SetMarketFeedsCommand request,
        CancellationToken cancellationToken
    )
    {
        await settingsStore.SaveMarketFeedsEnabledAsync(request.Enabled, cancellationToken);
        feedsSwitch.Set(request.Enabled);
        return request.Enabled;
    }
}
