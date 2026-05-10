using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.ChangePassword;

public class ChangePasswordCommandHandler(
    IUserAuthRepository userAuthRepository,
    ITransactionService transactionService,
    ILogger<ChangePasswordCommandHandler> logger
) : CommandHandler<ChangePasswordCommand, bool>(transactionService, logger)
{
    protected override async Task<bool> HandleCommandAsync(
        ChangePasswordCommand request,
        CancellationToken cancellationToken
    )
    {
        await userAuthRepository.ChangePasswordAsync(
            request.UserId.Value.ToString(),
            request.CurrentPassword.Value,
            request.NewPassword.Value,
            cancellationToken
        );
        return true;
    }
}
