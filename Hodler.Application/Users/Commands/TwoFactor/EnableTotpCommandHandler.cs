using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.TwoFactor;

public class EnableTotpCommandHandler(
    IUserAuthRepository userAuthRepository,
    ITransactionService transactionService,
    ILogger<EnableTotpCommandHandler> logger
) : CommandHandler<EnableTotpCommand, IReadOnlyCollection<string>>(
    transactionService,
    logger
)
{
    protected override Task<IReadOnlyCollection<string>> HandleCommandAsync(
        EnableTotpCommand request,
        CancellationToken cancellationToken
    ) => userAuthRepository.EnableTotpAsync(
        request.UserId,
        request.Code,
        cancellationToken
    );
}