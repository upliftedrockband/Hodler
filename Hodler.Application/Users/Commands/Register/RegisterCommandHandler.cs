using Hodler.Application.Shared.Commands;
using Hodler.Application.Users.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.Register;

public class RegisterCommandHandler(
    IUserAuthRepository userAuthRepository,
    IAuthTokenIssuer authTokenIssuer,
    ITransactionService transactionService,
    ILogger<RegisterCommandHandler> logger
) : CommandHandler<RegisterCommand, AuthTokens>(transactionService, logger)
{
    protected override async Task<AuthTokens> HandleCommandAsync(
        RegisterCommand request,
        CancellationToken cancellationToken
    )
    {
        var user = await userAuthRepository.RegisterAsync(
            request.Email.Address,
            request.Password.Value,
            cancellationToken
        );

        var tokens = await authTokenIssuer.IssueTokensAsync(user, cancellationToken);

        return tokens;
    }
}