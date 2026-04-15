using Hodler.Application.Shared.Queries;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Services;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Queries.PortfolioSummary;

public class PortfolioSummaryQueryHandler(IServiceScopeFactory serviceScopeFactory, ILogger<PortfolioSummaryQueryHandler> logger)
    : QueryHandler<PortfolioSummaryQuery, PortfolioSummaryInfo>(logger)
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