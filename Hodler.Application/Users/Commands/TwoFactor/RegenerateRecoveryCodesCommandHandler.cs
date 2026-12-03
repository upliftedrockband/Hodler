using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.TwoFactor;

public class RegenerateRecoveryCodesCommandHandler(
    IUserAuthRepository userAuthRepository,
    ITransactionService transactionService,
    ILogger<RegenerateRecoveryCodesCommandHandler> logger
) : CommandHandler<RegenerateRecoveryCodesCommand, IReadOnlyCollection<string>>(
    transactionService,
    logger
)
{
    protected override Task<IReadOnlyCollection<string>> HandleCommandAsync(
        RegenerateRecoveryCodesCommand request,
        CancellationToken cancellationToken
    ) => userAuthRepository.RegenerateRecoveryCodesAsync(
        request.UserId,
        request.Code,
        cancellationToken
    );
}