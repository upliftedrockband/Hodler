using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;
using Hodler.Domain.Users.Ports;
using Hodler.Domain.Users.Services;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.UpdateUserLanguage;

public class UpdateUserLanguageCommandHandler(
    IServiceScopeFactory serviceScopeFactory,
    ITransactionService transactionService,
    ILogger<UpdateUserLanguageCommandHandler> logger
) : CommandHandler<UpdateUserLanguageCommand, IResult>(transactionService, logger)
{
    protected override async Task<IResult> HandleCommandAsync(
        UpdateUserLanguageCommand request,
        CancellationToken cancellationToken)
    {
        using var scope = serviceScopeFactory.CreateScope();
        var queryService = scope.ServiceProvider.GetRequiredService<IUserSettingsQueryService>();
        var repo = scope.ServiceProvider.GetRequiredService<IUserRepository>();

        var user = await queryService.GetUserAsync(request.UserId, cancellationToken);
        user.UpdateUserSettings(user.UserSettings.WithLanguage(request.Language));
        await repo.StoreAsync(user, cancellationToken);

        return new SuccessResult();
    }
}
