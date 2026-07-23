using Hodler.Application.Shared.Queries;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Services;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Queries.UserAccountSettings;

public class UserAccountSettingsQueryHandler(IServiceScopeFactory serviceScopeFactory, ILogger<UserAccountSettingsQueryHandler> logger)
    : QueryHandler<UserAccountSettingsQuery, AppConfiguration>(logger)
{
    protected override async Task<AppConfiguration> HandleQueryAsync(
        UserAccountSettingsQuery request,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(request);

        using var scope = serviceScopeFactory.CreateScope();
        var userSettingsQueryService = scope.ServiceProvider.GetRequiredService<IUserSettingsQueryService>();

        var user = await userSettingsQueryService.GetUserAsync(request.UserId, cancellationToken);
        var userSettings = user.UserSettings;

        var portfolioQueryService = scope.ServiceProvider.GetRequiredService<IPortfolioQueryService>();
        var portfolio = await portfolioQueryService.FindPortfolioAsync(request.UserId, cancellationToken);

        if (portfolio == null)
        {
            throw new InvalidOperationException($"Portfolio not found for user {request.UserId}");
        }

        return new AppConfiguration(
            userSettings.UserSettingsId,
            request.UserId,
            userSettings.Theme,
            portfolio.DisplayCurrency,
            portfolio.TaxExemptionMinimumHoldingPeriod,
            user.Email.Value,
            user.DisplayName.Value,
            userSettings.AvatarBlob,
            userSettings.AvatarContentType,
            userSettings.Language
        );
    }
}