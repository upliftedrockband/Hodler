using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Ports;

namespace Hodler.Application.Users.Commands.Logout;

public class LogoutCommandHandler(
    IUserAuthRepository userAuthRepository,
    ITransactionService transactionService
) : CommandHandler<LogoutCommand, bool>(transactionService)
{
    protected override async Task<bool> HandleCommandAsync(
        LogoutCommand request,
        CancellationToken cancellationToken
    )
    {
        await userAuthRepository.UpdateRefreshTokenAsync(
            request.UserId.Value.ToString(),
            tokenHash: null,
            expiry: null,
            cancellationToken
        );

        return true;
    }
}
