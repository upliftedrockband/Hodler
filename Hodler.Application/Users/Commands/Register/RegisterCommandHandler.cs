using Hodler.Application.Shared.Commands;
using Hodler.Application.Users.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.Register;

public class RegisterCommandHandler(
    IUserAuthRepository userAuthRepository,
    IUserRegistry userRegistry,
    IRegistrationStatusProvider registrationStatusProvider,
    IAuthTokenIssuer authTokenIssuer,
    ITransactionService transactionService,
    ILogger<RegisterCommandHandler> logger
) : CommandHandler<RegisterCommand, AuthTokens>(transactionService, logger)
{
    public const string RegistrationClosedMessage = "Registration is closed on this instance.";

    /// <summary>
    /// A refused sign-up (closed registration, duplicate address, weak password) is
    /// deterministic; retrying it only delays the answer.
    /// </summary>
    protected override bool ShouldRetry(Exception ex) =>
        ex is not RegistrationException && base.ShouldRetry(ex);

    protected override async Task<AuthTokens> HandleCommandAsync(
        RegisterCommand request,
        CancellationToken cancellationToken
    )
    {
        // Held until the command transaction ends, so the "is this the first account?"
        // check and the insert cannot interleave with a concurrent sign-up.
        await userRegistry.LockRegistrationAsync(cancellationToken);

        var status = await registrationStatusProvider.GetAsync(cancellationToken);

        if (!status.IsOpen)
            throw new RegistrationException([RegistrationClosedMessage]);

        // The first account (or the first one after every administrator was deleted) is the
        // administrator. Role assignment happens before tokens are issued so the first sign-in
        // already carries the role.
        var makeAdministrator = !await userRegistry.AnyAdministratorExistsAsync(cancellationToken);

        var user = await userAuthRepository.RegisterAsync(
            request.Email.Address,
            request.Password.Value,
            cancellationToken
        );

        if (makeAdministrator)
            await userRegistry.MakeAdministratorAsync(user.Id, cancellationToken);

        var tokens = await authTokenIssuer.IssueTokensAsync(user, cancellationToken);

        return tokens;
    }
}
