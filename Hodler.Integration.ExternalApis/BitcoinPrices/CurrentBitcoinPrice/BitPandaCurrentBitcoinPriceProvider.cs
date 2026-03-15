using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Shared.Models;

namespace Hodler.Integration.ExternalApis.BitcoinPrices.CurrentBitcoinPrice;

public class BitPandaCurrentBitcoinPriceProvider : ICurrentBitcoinPriceProvider
{
    private readonly IBitPandaTickerApiClient _bitPandaTickerApiClient;

    public BitPandaCurrentBitcoinPriceProvider(IBitPandaTickerApiClient bitPandaTickerApiClient)
    {
        _bitPandaTickerApiClient = bitPandaTickerApiClient;
    }

    public async Task<FiatAmount> GetCurrentBitcoinPriceInAmericanDollarsAsync(CancellationToken cancellationToken)
    {
        var priceCatalog = await GetBitcoinPriceCatalogAsync(cancellationToken);

        return priceCatalog.GetPrice(FiatCurrency.UsDollar);
    }

    public async Task<IFiatAmountCatalog> GetBitcoinPriceCatalogAsync(CancellationToken cancellationToken)
    {
        return await _bitPandaTickerApiClient.GetBitcoinPriceCatalogAsync(cancellationToken);
    }

    public async Task<FiatAmount> GetCurrentBitcoinPriceAsync(FiatCurrency displayCurrency, CancellationToken cancellationToken)
    {
        var priceCatalog = await GetBitcoinPriceCatalogAsync(cancellationToken);

        return priceCatalog.GetPrice(displayCurrency);
    }
}