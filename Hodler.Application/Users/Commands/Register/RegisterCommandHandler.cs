using Hodler.Application.Shared.Commands;
using Hodler.Application.Users.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;

namespace Hodler.Application.Users.Commands.Register;

public class RegisterCommandHandler(
    IUserAuthRepository userAuthRepository,
    IAuthTokenIssuer authTokenIssuer,
    ITransactionService transactionService
) : CommandHandler<RegisterCommand, AuthTokens>(transactionService)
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

        return await authTokenIssuer.IssueTokensAsync(user, cancellationToken);
    }
}
