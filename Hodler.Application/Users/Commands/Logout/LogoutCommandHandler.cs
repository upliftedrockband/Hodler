using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.Logout;

public class LogoutCommandHandler(
    IUserAuthRepository userAuthRepository,
    ITransactionService transactionService,
    ILogger<LogoutCommandHandler> logger
) : CommandHandler<LogoutCommand, bool>(transactionService, logger)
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