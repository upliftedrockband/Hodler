using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Failures;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.DeleteAccount;

public class DeleteAccountCommandHandler(
    IUserAuthRepository userAuthRepository,
    IUserAdministrationRepository userAdministrationRepository,
    IUserDeletionService userDeletionService,
    ITransactionService transactionService,
    ILogger<DeleteAccountCommandHandler> logger
) : CommandHandler<DeleteAccountCommand, bool>(transactionService, logger)
{
    protected override Task<bool> HandleCommandAsync(
        DeleteAccountCommand request,
        CancellationToken cancellationToken
    ) => DeleteUserAccount.HandleAsync(
        request.UserId.Value.ToString(),
        request.Password.Value,
        request.TwoFactorCode,
        userAuthRepository,
        userAdministrationRepository,
        userDeletionService,
        cancellationToken
    );
}

/// <summary>Shared by the self-service and administrator deletion paths.</summary>
internal static class DeleteUserAccount
{
    public static async Task<bool> HandleAsync(
        string userId,
        string? password,
        string? twoFactorCode,
        IUserAuthRepository userAuthRepository,
        IUserAdministrationRepository userAdministrationRepository,
        IUserDeletionService userDeletionService,
        CancellationToken cancellationToken
    )
    {
        if (password is not null && !await userAuthRepository.CheckPasswordAsync(userId, password, cancellationToken))
            throw new AuthenticationException("Invalid password.");

        var twoFactor = await userAuthRepository.GetTwoFactorStateAsync(userId, cancellationToken);
        if (twoFactor.TotpEnabled)
        {
            if (string.IsNullOrWhiteSpace(twoFactorCode)
                || !await userAuthRepository.VerifySecondFactorAsync(userId, twoFactorCode, cancellationToken))
                throw new AuthenticationException("Invalid verification code.");
        }

        // The last administrator may delete their own account only when nobody else relies on
        // it: an instance without accounts assigns the role to the next sign-up.
        var users = await userAdministrationRepository.ListUsersAsync(cancellationToken);
        var self = users.FirstOrDefault(user => user.Id == userId);
        var otherAdmins = users.Count(user => user.IsAdmin && user.Id != userId);
        if (self?.IsAdmin == true && otherAdmins == 0 && users.Count > 1)
            throw DomainException.CreateFrom(new LastAdministratorFailure());

        await userDeletionService.DeleteUserAsync(userId, cancellationToken);
        return true;
    }
}
