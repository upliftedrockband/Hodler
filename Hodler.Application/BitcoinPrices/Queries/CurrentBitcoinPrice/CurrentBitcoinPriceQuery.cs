using Hodler.Domain.Shared.Models;
using MediatR;

namespace Hodler.Application.BitcoinPrices.Queries.CurrentBitcoinPrice;

/// <summary>
/// Asks for the market price of one bitcoin in a currency the client displays.
/// The signed-out landing page uses it to price its fiat donation presets, so
/// the query deliberately takes no portfolio or user.
/// </summary>
public class CurrentBitcoinPriceQuery : IRequest<FiatAmount>
{
    public FiatCurrency FiatCurrency { get; }

    public CurrentBitcoinPriceQuery(FiatCurrency fiatCurrency)
    {
        ArgumentNullException.ThrowIfNull(fiatCurrency);

        FiatCurrency = fiatCurrency;
    }
}
