using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;
using Hodler.Domain.Users.Ports;
using Hodler.Domain.Users.Services;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.UpdateUserTheme;

public class UpdateUserThemeCommandHandler(
    IServiceScopeFactory serviceScopeFactory,
    ITransactionService transactionService,
    ILogger<UpdateUserThemeCommandHandler> logger
) : CommandHandler<UpdateUserThemeCommand, IResult>(transactionService, logger)
{
    protected override async Task<IResult> HandleCommandAsync(
        UpdateUserThemeCommand request,
        CancellationToken cancellationToken)
    {
        using var scope = serviceScopeFactory.CreateScope();
        var queryService = scope.ServiceProvider.GetRequiredService<IUserSettingsQueryService>();
        var repo = scope.ServiceProvider.GetRequiredService<IUserRepository>();

        var user = await queryService.GetUserAsync(request.UserId, cancellationToken);
        user.UpdateUserSettings(user.UserSettings.WithTheme(request.Theme));
        await repo.StoreAsync(user, cancellationToken);

        return new SuccessResult();
    }
}
