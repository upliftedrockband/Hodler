using Hodler.Application.Shared.Queries;
using Hodler.Domain.Portfolios.Services;
using Mapster;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Queries.PortfolioInfo;

public class PortfolioInfoQueryHandler(IServiceScopeFactory serviceScopeFactory, ILogger<PortfolioInfoQueryHandler> logger)
    : QueryHandler<PortfolioInfoQuery, Domain.Portfolios.Models.PortfolioInfo>(logger)
{
    protected override async Task<Domain.Portfolios.Models.PortfolioInfo> HandleQueryAsync(
        PortfolioInfoQuery request,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(request);

        using var scope = serviceScopeFactory.CreateScope();
        var service = scope.ServiceProvider.GetRequiredService<IPortfolioQueryService>();

        var portfolio = await service.FindOrCreatePortfolioAsync(request.UserId, cancellationToken);

        var portfolioInfo = portfolio.Adapt<Domain.Portfolios.Models.PortfolioInfo>();

        return portfolioInfo;
    }
}