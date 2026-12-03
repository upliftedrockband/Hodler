namespace Hodler.Integration.Repositories.BitcoinPrices.Seed;

/// <summary>
/// A daily close of one fiat currency. Used by the seed file and by the
/// <c>Hodler.PriceHistoryImport</c> tool; it deliberately does not depend on EF.
/// </summary>
public readonly record struct BitcoinPriceSeedPoint(DateOnly Date, int Currency, decimal Close);
