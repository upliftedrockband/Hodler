using Hodler.Application.Shared.Queries;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.BitcoinPrices.Queries.BitcoinPriceHistory;

public class BitcoinPriceHistoryQueryHandler(
    IServiceScopeFactory serviceScopeFactory,
    ILogger<BitcoinPriceHistoryQueryHandler> logger
) : QueryHandler<BitcoinPriceHistoryQuery, IReadOnlyCollection<IBitcoinPrice>>(logger)
{
    protected override async Task<IReadOnlyCollection<IBitcoinPrice>> HandleQueryAsync(
        BitcoinPriceHistoryQuery request,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(request);

        using var scope = serviceScopeFactory.CreateScope();
        var provider = scope.ServiceProvider.GetRequiredService<IHistoricalBitcoinPriceProvider>();

        var prices = await provider.GetHistoricalPriceOfDateIntervalAsync(
            request.FiatCurrency,
            request.From,
            request.To,
            cancellationToken
        );

        // The provider returns a lookup by date for a direct comparison; the card reads a window,
        // so hand it back oldest first.
        return prices.Values.OrderBy(price => price.Date).ToList();
    }
}
