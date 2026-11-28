using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Ports;
using MediatR;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.TwoFactor;

public class DisableTwoFactorCommandHandler(
    IUserAuthRepository userAuthRepository,
    ITransactionService transactionService,
    ILogger<DisableTwoFactorCommandHandler> logger
) : CommandHandler<DisableTwoFactorCommand, Unit>(transactionService, logger)
{
    protected override async Task<Unit> HandleCommandAsync(
        DisableTwoFactorCommand request,
        CancellationToken cancellationToken
    )
    {
        await userAuthRepository.DisableTwoFactorAsync(
            request.UserId,
            request.Password,
            request.Code,
            cancellationToken
        );
        return Unit.Value;
    }
}