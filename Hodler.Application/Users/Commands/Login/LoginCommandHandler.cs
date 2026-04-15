using Hodler.Application.Shared.Commands;
using Hodler.Application.Users.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.Login;

public class LoginCommandHandler(
    IUserAuthRepository userAuthRepository,
    IAuthTokenIssuer authTokenIssuer,
    ITransactionService transactionService,
    ILogger<LoginCommandHandler> logger
) : CommandHandler<LoginCommand, AuthTokens>(transactionService, logger)
{
    protected override async Task<AuthTokens> HandleCommandAsync(
        LoginCommand request,
        CancellationToken cancellationToken
    )
    {
        var user = await userAuthRepository.ValidateCredentialsAsync(
            request.Email.Address,
            request.Password.Value,
            cancellationToken
        );

        if (user is null)
            throw new AuthenticationException("Invalid email or password.");

        return await authTokenIssuer.IssueTokensAsync(user, cancellationToken);
    }
}