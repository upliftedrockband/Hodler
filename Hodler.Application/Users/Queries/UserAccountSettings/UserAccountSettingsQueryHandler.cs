using Hodler.Application.Shared.Queries;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Services;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.Application.Users.Queries.UserAccountSettings;

public class UserAccountSettingsQueryHandler(IServiceScopeFactory serviceScopeFactory)
    : RetryQueryHandlerBase<UserAccountSettingsQuery, UserSettings>
{
    protected override async Task<UserSettings> HandleQueryAsync(
        UserAccountSettingsQuery request,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(request);

        using var scope = serviceScopeFactory.CreateScope();
        var service = scope.ServiceProvider.GetRequiredService<IUserSettingsQueryService>();

        var userSettings = await service.GetAccountSettings(request.UserId, cancellationToken);

        return userSettings;
    }
}