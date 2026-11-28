using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.TwoFactor;

public class BeginTotpSetupCommandHandler(
    IUserAuthRepository userAuthRepository,
    ITransactionService transactionService,
    ILogger<BeginTotpSetupCommandHandler> logger
) : CommandHandler<BeginTotpSetupCommand, TotpSetup>(transactionService, logger)
{
    protected override Task<TotpSetup> HandleCommandAsync(
        BeginTotpSetupCommand request,
        CancellationToken cancellationToken
    ) => userAuthRepository.BeginTotpSetupAsync(request.UserId, cancellationToken);
}