using Hodler.Domain.Shared.Models;
using MediatR;

namespace Hodler.Application.BitcoinPrices.Queries.BitcoinPriceAtDate;

/// <summary>
/// Looks up the closing market price of one bitcoin in the requested currency on a given day.
/// The client uses it to prefill the fiat amount when a transaction date is chosen.
/// </summary>
public class BitcoinPriceAtDateQuery : IRequest<FiatAmount?>
{
    public FiatCurrency FiatCurrency { get; }
    public DateOnly Date { get; }

    public BitcoinPriceAtDateQuery(FiatCurrency fiatCurrency, DateOnly date)
    {
        ArgumentNullException.ThrowIfNull(fiatCurrency);

        FiatCurrency = fiatCurrency;
        Date = date;
    }
}
