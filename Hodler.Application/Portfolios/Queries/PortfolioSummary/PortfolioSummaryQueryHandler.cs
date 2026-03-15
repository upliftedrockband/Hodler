using Hodler.Application.Shared.Queries;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Services;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.Application.Portfolios.Queries.PortfolioSummary;

public class PortfolioSummaryQueryHandler(IServiceScopeFactory serviceScopeFactory)
    : RetryQueryHandlerBase<PortfolioSummaryQuery, PortfolioSummaryInfo>
{
    protected override async Task<PortfolioSummaryInfo> HandleQueryAsync(
        PortfolioSummaryQuery request,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(request);

        using var scope = serviceScopeFactory.CreateScope();
        var service = scope.ServiceProvider.GetRequiredService<IPortfolioQueryService>();

        var summaryReport = await service.GetPortfolioSummaryAsync(request.UserId, cancellationToken);

        return summaryReport;
    }
}