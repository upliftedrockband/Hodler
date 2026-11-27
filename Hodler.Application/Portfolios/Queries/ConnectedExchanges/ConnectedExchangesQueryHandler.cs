using Hodler.Application.Shared.Queries;
 using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Portfolios.Models.ConnectedExchanges;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Services;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Queries.ConnectedExchanges;

public class ConnectedExchangesQueryHandler(IServiceScopeFactory serviceScopeFactory, ILogger<ConnectedExchangesQueryHandler> logger)
    : QueryHandler<ConnectedExchangesQuery, IReadOnlyCollection<ConnectedExchangeView>>(logger)
{
    protected override async Task<IReadOnlyCollection<ConnectedExchangeView>> HandleQueryAsync(
        ConnectedExchangesQuery query,
        CancellationToken cancellationToken
    )
    {
        using var scope = serviceScopeFactory.CreateScope();
        var portfolioQueryService = scope.ServiceProvider.GetRequiredService<IPortfolioQueryService>();
        var userSettingsQueryService = scope.ServiceProvider.GetRequiredService<IUserSettingsQueryService>();

        var exchanges = await portfolioQueryService
            .RetrieveConnectedExchangesAsync(query.UserId, cancellationToken);

        if (exchanges.Count == 0)
            return [];

        var user = await userSettingsQueryService.GetUserAsync(query.UserId, cancellationToken);

        return exchanges
            .Select(exchange => new ConnectedExchangeView(
                exchange,
                MaskedApiKeyFor(user, exchange.ExchangeName)
            ))
            .ToList();
    }

    private static string? MaskedApiKeyFor(IUser user, CryptoExchangeName exchangeName)
    {
        if (!Enum.TryParse<ApiKeyName>(exchangeName.ToString(), ignoreCase: false, out var apiKeyName))
            return null;

        return user.ApiKeys
            .FirstOrDefault(apiKey => apiKey.ApiKeyName == apiKeyName)
            ?.MaskedValue;
    }
}
