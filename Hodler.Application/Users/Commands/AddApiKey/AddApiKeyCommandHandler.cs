using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Services;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.AddApiKey;

public class AddApiKeyCommandHandler(
    IUserSettingsService userSettingsService,
    ITransactionService transactionService,
    ILogger<AddApiKeyCommandHandler> logger
) : CommandHandler<AddApiKeyCommand, bool>(transactionService, logger)
{
    protected override Task<bool> HandleCommandAsync(
        AddApiKeyCommand request,
        CancellationToken cancellationToken
    ) => userSettingsService.AddApiKeyAsync(
        request.ApiKeyName,
        request.Value,
        request.UserId,
        request.Secret,
        request.Passphrase,
        cancellationToken
    );
}