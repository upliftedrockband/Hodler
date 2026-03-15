using Hodler.Application.Shared.Queries;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Services;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.Application.Portfolios.Queries.PortfolioValueChart;

public class PortfolioValueChartQueryHandler(IServiceScopeFactory serviceScopeFactory)
    : RetryQueryHandlerBase<PortfolioValueChartQuery, PortfolioValueChartInfo>
{
    protected override async Task<PortfolioValueChartInfo> HandleQueryAsync(
        PortfolioValueChartQuery request,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(request);

        using var scope = serviceScopeFactory.CreateScope();
        var service = scope.ServiceProvider.GetRequiredService<IPortfolioQueryService>();

        var portfolioValueChart = await service.CalculatePortfolioValueChartAsync(request.UserId, cancellationToken);

        return portfolioValueChart;
    }
}