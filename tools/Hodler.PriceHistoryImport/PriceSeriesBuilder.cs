using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.Shared.Models;
using Hodler.Integration.Repositories.BitcoinPrices.Seed;
using Hodler.PriceHistoryImport.Sources;

namespace Hodler.PriceHistoryImport;

internal sealed record PriceSeriesResult(
    IReadOnlyList<BitcoinPriceSeedPoint> Points,
    string UsdSource,
    string EurSource,
    string OtherCurrenciesSource,
    string RecentFallback,
    IReadOnlyDictionary<string, int> CurrencyRows
);

/// <summary>
/// Builds the daily close of every supported currency:
/// <list type="number">
/// <item>BTC-USD from Bitstamp, with blockchain.info averages for the 2010–2011 days Bitstamp
///   does not cover.</item>
/// <item>BTC-EUR from Bitstamp where it exists, otherwise BTC-USD × ECB EUR/USD.</item>
/// <item>Every other currency as BTC-EUR × the ECB reference rate.</item>
/// </list>
/// CoinGecko fills the most recent 365 days when a primary source is missing (free plan window).
/// </summary>
internal sealed class PriceSeriesBuilder(
    BlockchainInfoSource blockchainInfo,
    BitstampSource bitstamp,
    EcbFxSource ecb,
    CoinGeckoSource coinGecko
)
{
    public static readonly DateOnly Floor = new(2010, 7, 17);

    private const int Decimals = 6;

    public async Task<PriceSeriesResult> BuildAsync(
        DateOnly from,
        DateOnly to,
        bool eurFromUsd,
        CancellationToken cancellationToken
    )
    {
        if (from < Floor)
            from = Floor;

        if (from > to)
            throw new ArgumentException($"The range {from:yyyy-MM-dd}..{to:yyyy-MM-dd} is invalid.");

        Console.WriteLine($"Building daily bitcoin prices {from:yyyy-MM-dd}..{to:yyyy-MM-dd}");

        var (usd, usdSource) = await BuildUsdSeriesAsync(from, to, cancellationToken);
        var coinGeckoFilled = 0;

        if (usd.Count > 0 && usd.Keys.Min() > from)
            Console.WriteLine(
                $"  note: free sources have no BTC price before {usd.Keys.Min():yyyy-MM-dd}; {from:yyyy-MM-dd}..{usd.Keys.Min().AddDays(-1):yyyy-MM-dd} is left empty"
            );

        coinGeckoFilled += await FillRecentGapsAsync(usd, FiatCurrency.UsDollar, from, to, cancellationToken);

        var eur = new SortedDictionary<DateOnly, decimal>();
        DateOnly? bitstampEurFrom = null;
        DateOnly? bitstampEurTo = null;

        if (!eurFromUsd)
        {
            var bitstampEur = await bitstamp.GetDailyClosesAsync("btceur", from, to, cancellationToken);

            foreach (var (date, close) in bitstampEur)
            {
                if (!usd.ContainsKey(date) || close <= 0)
                    continue;

                eur[date] = Round(close);
                bitstampEurFrom = bitstampEurFrom is null || date < bitstampEurFrom ? date : bitstampEurFrom;
                bitstampEurTo = bitstampEurTo is null || date > bitstampEurTo ? date : bitstampEurTo;
            }

            Console.WriteLine(
                bitstampEurFrom is { } eurFrom
                    ? $"  Bitstamp BTC/EUR: {eur.Count} closes ({eurFrom:yyyy-MM-dd}..{bitstampEurTo:yyyy-MM-dd})"
                    : "  Bitstamp BTC/EUR: no candles returned, EUR will be derived from USD"
            );
        }

        // ECB publishes USD per EUR; invert it once and forward fill to every calendar day.
        var usdPerEur = await ecb.GetDailyRatesAsync(
            FiatCurrency.UsDollar.Ticker,
            from.AddDays(-10),
            to,
            cancellationToken
        );
        var eurPerUsd = ForwardFill(
            usdPerEur.ToDictionary(
                entry => entry.Key,
                entry => entry.Value > 0 ? 1m / entry.Value : 0m
            ),
            from,
            to
        );

        if (usdPerEur.Count == 0)
            throw new InvalidOperationException("The ECB USD/EUR series is empty; cannot derive EUR prices.");

        foreach (var (date, usdClose) in usd)
        {
            if (eur.ContainsKey(date))
                continue;

            if (eurPerUsd.TryGetValue(date, out var rate) && rate > 0)
                eur[date] = Round(usdClose * rate);
        }

        coinGeckoFilled += await FillRecentGapsAsync(eur, FiatCurrency.Euro, from, to, cancellationToken);

        Report("EUR", eur, from, to);

        List<BitcoinPriceSeedPoint> points =
        [
            .. usd.Select(entry => new BitcoinPriceSeedPoint(
                entry.Key,
                FiatCurrency.UsDollar.Id,
                entry.Value
            )),
            .. eur.Select(entry => new BitcoinPriceSeedPoint(
                entry.Key,
                FiatCurrency.Euro.Id,
                entry.Value
            ))
        ];

        foreach (var currency in IFiatAmountCatalog.SupportedFiatCurrencies.Where(currency =>
                     !currency.IsUsDollar() && currency.Id != FiatCurrency.Euro.Id))
        {
            var rates = await ecb.GetDailyRatesAsync(
                currency.Ticker,
                from.AddDays(-10),
                to,
                cancellationToken
            );

            if (rates.Count == 0)
            {
                Console.WriteLine($"  {currency.Ticker}: no ECB reference rates, skipping");
                continue;
            }

            var dailyRates = ForwardFill(rates, from, to);
            var series = new SortedDictionary<DateOnly, decimal>();

            foreach (var (date, eurClose) in eur)
            {
                if (dailyRates.TryGetValue(date, out var rate) && rate > 0)
                    series[date] = Round(eurClose * rate);
            }

            coinGeckoFilled += await FillRecentGapsAsync(
                series,
                currency,
                from,
                to,
                cancellationToken
            );

            Report(currency.Ticker, series, from, to);

            points.AddRange(
                series.Select(entry => new BitcoinPriceSeedPoint(
                    entry.Key,
                    currency.Id,
                    entry.Value
                ))
            );
        }

        var ordered = points
            .OrderBy(point => FiatCurrency.GetById(point.Currency).Ticker, StringComparer.Ordinal)
            .ThenBy(point => point.Date)
            .ToList();

        var counts = ordered
            .GroupBy(point => FiatCurrency.GetById(point.Currency).Ticker)
            .ToDictionary(group => group.Key, group => group.Count());

        Console.WriteLine($"Built {ordered.Count} rows for {counts.Count} currencies.");

        return new PriceSeriesResult(
            ordered,
            usdSource,
            eurFromUsd
                ? "BTC-USD x ECB EUR/USD (forced with --eur-from-usd)"
                : $"Bitstamp BTC/EUR{(bitstampEurFrom is { } fromDate ? $" ({fromDate:yyyy-MM-dd}..{bitstampEurTo:yyyy-MM-dd})" : string.Empty)}, derived from BTC-USD x ECB EUR/USD before that",
            "BTC/EUR x ECB reference rate, forward filled over weekends and TARGET holidays",
            coinGeckoFilled > 0
                ? $"CoinGecko market_chart/range filled {coinGeckoFilled} recent days (free plan: last 365 days)"
                : "CoinGecko was not needed",
            counts
        );
    }

    private async Task<(SortedDictionary<DateOnly, decimal> Usd, string Description)> BuildUsdSeriesAsync(
        DateOnly from,
        DateOnly to,
        CancellationToken cancellationToken
    )
    {
        var usd = new SortedDictionary<DateOnly, decimal>();

        var blockchainInfoPrices = await blockchainInfo.GetDailyAverageAsync(cancellationToken);

        foreach (var (date, close) in blockchainInfoPrices)
        {
            if (date >= from && date <= to && close > 0)
                usd[date] = Round(close);
        }

        var blockchainCount = usd.Count;

        var bitstampUsd = await bitstamp.GetDailyClosesAsync("btcusd", from, to, cancellationToken);

        var bitstampFrom = (DateOnly?)null;
        var bitstampTo = (DateOnly?)null;

        foreach (var (date, close) in bitstampUsd)
        {
            if (date >= from && close > 0)
            {
                usd[date] = Round(close);
                bitstampFrom = bitstampFrom is null || date < bitstampFrom ? date : bitstampFrom;
                bitstampTo = bitstampTo is null || date > bitstampTo ? date : bitstampTo;
            }
        }

        Console.WriteLine(
            $"  blockchain.info: {blockchainCount} daily averages; Bitstamp BTC/USD: {bitstampUsd.Count} closes"
        );

        Report("USD", usd, from, to);

        var description = bitstampFrom is { } firstBitstamp && usd.Count > 0
            ? $"Bitstamp BTC/USD closes ({firstBitstamp:yyyy-MM-dd}..{bitstampTo:yyyy-MM-dd}), blockchain.info daily average before that"
            : usd.Count > 0
                ? $"blockchain.info daily average ({usd.Keys.Min():yyyy-MM-dd}..{usd.Keys.Max():yyyy-MM-dd})"
                : "none";

        return (usd, description);
    }

    private async Task<int> FillRecentGapsAsync(
        SortedDictionary<DateOnly, decimal> series,
        FiatCurrency currency,
        DateOnly from,
        DateOnly to,
        CancellationToken cancellationToken
    )
    {
        var windowStart = CoinGeckoSource.FreePlanWindowStart;
        var gapFrom = from > windowStart ? from : windowStart;

        if (gapFrom > to)
            return 0;

        var expected = to.DayNumber - gapFrom.DayNumber + 1;
        var present = series.Keys.Count(date => date >= gapFrom && date <= to);

        if (present >= expected)
            return 0;

        try
        {
            var prices = await coinGecko.GetDailyClosesAsync(currency.Ticker, gapFrom, to, cancellationToken);
            var filled = 0;

            foreach (var (date, close) in prices)
            {
                if (date < gapFrom || date > to || close <= 0 || series.ContainsKey(date))
                    continue;

                series[date] = Round(close);
                filled++;
            }

            if (filled > 0)
                Console.WriteLine($"  {currency.Ticker}: CoinGecko filled {filled} recent days");

            return filled;
        }
        catch (Exception exception) when (exception is not OperationCanceledException)
        {
            Console.WriteLine($"  {currency.Ticker}: CoinGecko fallback failed: {exception.Message}");
            return 0;
        }
    }

    private static Dictionary<DateOnly, decimal> ForwardFill(
        IReadOnlyDictionary<DateOnly, decimal> values,
        DateOnly from,
        DateOnly to
    )
    {
        var ordered = values
            .Where(entry => entry.Key <= to && entry.Value > 0)
            .OrderBy(entry => entry.Key)
            .ToList();

        var result = new Dictionary<DateOnly, decimal>();
        var index = 0;
        decimal? current = null;

        for (var date = from; date <= to; date = date.AddDays(1))
        {
            while (index < ordered.Count && ordered[index].Key <= date)
                current = ordered[index++].Value;

            if (current is not null)
                result[date] = current.Value;
        }

        return result;
    }

    private static void Report(
        string currencyTicker,
        IReadOnlyDictionary<DateOnly, decimal> series,
        DateOnly from,
        DateOnly to
    )
    {
        if (series.Count == 0)
        {
            Console.WriteLine($"  {currencyTicker}: EMPTY");
            return;
        }

        var first = series.Keys.Min();
        var last = series.Keys.Max();
        var rangeFrom = first > from ? first : from;
        var rangeTo = last < to ? last : to;
        var expected = rangeTo.DayNumber - rangeFrom.DayNumber + 1;
        var present = series.Keys.Count(date => date >= rangeFrom && date <= rangeTo);

        Console.WriteLine(
            $"  {currencyTicker}: {series.Count} days ({first:yyyy-MM-dd}..{last:yyyy-MM-dd}), gaps in range: {expected - present}"
        );
    }

    private static decimal Round(decimal value) =>
        decimal.Round(value, Decimals, MidpointRounding.AwayFromZero);
}
