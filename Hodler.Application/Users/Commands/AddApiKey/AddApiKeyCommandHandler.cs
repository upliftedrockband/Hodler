using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Services;

namespace Hodler.Application.Users.Commands.AddApiKey;

public class AddApiKeyCommandHandler(
    IUserSettingsService userSettingsService,
    ITransactionService transactionService
) : TransactionalCommandHandlerBase<AddApiKeyCommand, bool>(transactionService)
{
    protected override Task<bool> HandleCommandAsync(
        AddApiKeyCommand request,
        CancellationToken cancellationToken
    ) => userSettingsService.AddApiKeyAsync(
        request.ApiKeyName,
        request.Value,
        request.UserId,
        request.Secret,
        cancellationToken
    );
}