using Hodler.Application.Shared.Queries;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Shared.Models;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.BitcoinPrices.Queries.CurrentBitcoinPrice;

/// <summary>
/// Reads the live ticker through the provider, which caches the reading for a
/// short interval. A burst of donation dialogs therefore costs one upstream
/// call, not one per dialog.
/// </summary>
public class CurrentBitcoinPriceQueryHandler(
    ICurrentBitcoinPriceProvider provider,
    ILogger<CurrentBitcoinPriceQueryHandler> logger
) : QueryHandler<CurrentBitcoinPriceQuery, FiatAmount>(logger)
{
    protected override Task<FiatAmount> HandleQueryAsync(
        CurrentBitcoinPriceQuery request,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(request);

        return provider.GetCurrentBitcoinPriceAsync(request.FiatCurrency, cancellationToken);
    }
}
