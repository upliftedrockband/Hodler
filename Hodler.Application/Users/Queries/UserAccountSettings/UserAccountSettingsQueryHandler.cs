using Hodler.Application.Shared.Queries;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Services;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.Application.Users.Queries.UserAccountSettings;

public class UserAccountSettingsQueryHandler(IServiceScopeFactory serviceScopeFactory)
    : QueryHandler<UserAccountSettingsQuery, AppConfiguration>
{
    protected override async Task<AppConfiguration> HandleQueryAsync(
        UserAccountSettingsQuery request,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(request);

        using var scope = serviceScopeFactory.CreateScope();
        var userSettingsQueryService = scope.ServiceProvider.GetRequiredService<IUserSettingsQueryService>();

        var userSettings = await userSettingsQueryService.GetAccountSettings(request.UserId, cancellationToken);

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
            portfolio.TaxExemptionMinimumHoldingPeriod
        );
    }
}