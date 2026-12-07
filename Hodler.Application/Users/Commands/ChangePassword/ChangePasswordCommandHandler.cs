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

        // End every existing session. Without this, a refresh token stolen before
        // the password change keeps minting access tokens for its whole lifetime.
        // Access tokens themselves expire within the configured short window.
        await userAuthRepository.UpdateRefreshTokenAsync(
            request.UserId.Value.ToString(),
            tokenHash: null,
            expiry: null,
            cancellationToken
        );

        return true;
    }
}
