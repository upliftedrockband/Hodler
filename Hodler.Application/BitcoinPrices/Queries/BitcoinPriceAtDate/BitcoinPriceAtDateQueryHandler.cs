using Hodler.Application.Shared.Queries;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Shared.Models;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.BitcoinPrices.Queries.BitcoinPriceAtDate;

public class BitcoinPriceAtDateQueryHandler(
    IServiceScopeFactory serviceScopeFactory,
    ILogger<BitcoinPriceAtDateQueryHandler> logger
) : QueryHandler<BitcoinPriceAtDateQuery, FiatAmount?>(logger)
{
    protected override async Task<FiatAmount?> HandleQueryAsync(
        BitcoinPriceAtDateQuery request,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(request);

        using var scope = serviceScopeFactory.CreateScope();
        var provider = scope.ServiceProvider.GetRequiredService<IHistoricalBitcoinPriceProvider>();

        try
        {
            var bitcoinPrice = await provider.GetHistoricalPriceOnDateAsync(
                request.FiatCurrency,
                request.Date,
                cancellationToken
            );

            return bitcoinPrice.Price;
        }
        catch (KeyNotFoundException)
        {
            // A day without a stored or retrievable price is a normal lookup miss, not a
            // server fault: the transaction form simply keeps the fiat amount empty.
            return null;
        }
    }
}
