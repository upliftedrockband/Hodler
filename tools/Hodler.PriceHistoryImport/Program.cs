using Hodler.PriceHistoryImport;
using Hodler.PriceHistoryImport.Sources;

if (args.Length == 0 || args[0] is "-h" or "--help" or "help")
{
    PrintUsage();
    return 0;
}

try
{
    var options = CommandOptions.Parse(args);

    return options.Command switch
    {
        "build" => await BuildAsync(options),
        "refresh" => await RefreshCommand.RunAsync(options, CancellationToken.None),
        "import" => await ImportAsync(options),
        "export" => await DatabaseCommands.ExportAsync(options, CancellationToken.None),
        "verify" => await DatabaseCommands.VerifyAsync(options, CancellationToken.None),
        "seed" => await SeedDatabaseCommand.RunAsync(options, CancellationToken.None),
        _ => throw new ArgumentException($"Unknown command '{options.Command}'.")
    };
}
catch (Exception exception)
{
    Console.Error.WriteLine(exception.Message);
    Console.Error.WriteLine();
    PrintUsage();
    return 1;
}

static async Task<int> BuildAsync(CommandOptions options)
{
    var (from, to) = PriceHistoryRange.Resolve(options);
    var output = options.Get("output") ?? "bitcoin-prices.csv.gz";

    using var httpClient = CreateHttpClient(options);
    var builder = CreateBuilder(httpClient);
    var result = await builder.BuildAsync(
        from,
        to,
        options.IsTrue("eur-from-usd"),
        CancellationToken.None
    );

    await SeedFile.WriteAsync(
        output,
        result.Points,
        new SeedMetadata(
            DateTimeOffset.UtcNow,
            from.ToString("yyyy-MM-dd"),
            to.ToString("yyyy-MM-dd"),
            PriceSeriesBuilder.Floor.ToString("yyyy-MM-dd"),
            result.UsdSource,
            result.EurSource,
            result.OtherCurrenciesSource,
            result.RecentFallback,
            result.Points.Count,
            result.CurrencyRows
        ),
        CancellationToken.None
    );

    return 0;
}

static async Task<int> ImportAsync(CommandOptions options)
{
    using var httpClient = CreateHttpClient(options);
    var builder = CreateBuilder(httpClient);

    return await DatabaseCommands.ImportAsync(options, builder, CancellationToken.None);
}

static CachedHttpClient CreateHttpClient(CommandOptions options) =>
    new(
        options.Get("cache-dir")
        ?? Path.Combine(Directory.GetCurrentDirectory(), ".price-cache"),
        !options.IsTrue("no-cache")
    );

static PriceSeriesBuilder CreateBuilder(CachedHttpClient httpClient) =>
    new(
        new BlockchainInfoSource(httpClient),
        new BitstampSource(httpClient),
        new EcbFxSource(httpClient),
        new CoinGeckoSource(httpClient)
    );

static void PrintUsage()
{
    Console.WriteLine(
        """
        Hodler price history import tool.

        Commands:
          build   Fetch the sources and write a gzip CSV seed (no database required).
          refresh Extend an existing seed through a new date (used by the release workflow).
          import  Fetch the sources and insert the missing rows into a database.
          export  Read the database and write a gzip CSV seed.
          verify  Report coverage and gaps for the stored prices.
          seed    Apply the seed embedded in Hodler.Integration.Repositories to a database.

        Options:
          --connection <string>   Npgsql connection string (or ConnectionStrings__HodlerDb;
                                  the legacy ConnectionStrings__hodler-db is accepted too).
          --from <yyyy-MM-dd>     First day. Defaults to 2010-07-17, the first BTC market price.
          --to <yyyy-MM-dd>       Last day. Defaults to yesterday (UTC).
          --output <path>         Seed file for build/export (default: bitcoin-prices.csv.gz).
          --cache-dir <path>      Raw response cache (default: ./.price-cache).
          --no-cache              Ignore and do not write the on-disk response cache.
          --dry-run               Report what import would insert without writing.
          --eur-from-usd          Derive BTC/EUR from BTC/USD × ECB instead of Bitstamp BTC/EUR.

        Examples:
          dotnet run --project tools/Hodler.PriceHistoryImport -- build \
            --output Hodler.Integration.Repositories/BitcoinPrices/Seed/bitcoin-prices.csv.gz

          dotnet run --project tools/Hodler.PriceHistoryImport -- refresh \
            --output Hodler.Integration.Repositories/BitcoinPrices/Seed/bitcoin-prices.csv.gz

          dotnet run --project tools/Hodler.PriceHistoryImport -- import \
            --connection "Host=localhost;Port=5432;Username=postgres;Password=...;Database=hodler-db" --dry-run
        """
    );
}
