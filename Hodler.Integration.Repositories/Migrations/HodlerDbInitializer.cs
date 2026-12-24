using System.Diagnostics;
using System.Reflection;
using Corz.Extensions.DateTime;
using Hodler.Domain.BitcoinPrices.Services;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Ports;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.Shared.Ports;
using Hodler.Integration.Repositories.BitcoinPrices.Context;
using Hodler.Integration.Repositories.BitcoinPrices.Seed;
using Hodler.Integration.Repositories.Portfolios.Context;
using Hodler.Integration.Repositories.Users.Context;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Logging;

namespace Hodler.Integration.Repositories.Migrations;

internal class HodlerDbInitializer(
    IServiceProvider serviceProvider,
    ILogger<HodlerDbInitializer> logger
) : BackgroundService
{
    private const string ActivitySourceName = "Migrations";
    private readonly ActivitySource _activitySource = new(ActivitySourceName);
    private readonly DateTimeOffset _startedAt = DateTimeOffset.UtcNow;

    protected override async Task ExecuteAsync(CancellationToken cancellationToken)
    {
        await InitializeHodlerDatabaseAsync(cancellationToken);
        await ClearStalePendingSyncRequestsAsync(cancellationToken);
        await EncryptLegacyApiKeysAsync(cancellationToken);
        await InitializeInstanceSettingsAsync(cancellationToken);
        await InitializeBitcoinPricesAsync(cancellationToken);
    }

    /// <summary>
    /// Applies the stored administrator choices that must be live before the first request and
    /// bootstraps the administrator role.
    /// </summary>
    private async Task InitializeInstanceSettingsAsync(CancellationToken cancellationToken)
    {
        try
        {
            using var scope = serviceProvider.CreateScope();
            var store = scope.ServiceProvider.GetRequiredService<IMarketFeedSettingsStore>();
            var feedsSwitch = scope.ServiceProvider.GetRequiredService<MarketFeedsSwitch>();
            var configuration = scope.ServiceProvider.GetRequiredService<IConfiguration>();

            // Administrator's stored choice wins; MARKET_FEEDS_ENABLED is the default until one exists.
            var stored = await store.GetStoredMarketFeedsEnabledAsync(cancellationToken);
            feedsSwitch.Set(stored ?? configuration.GetValue("Market:ExternalFeedsEnabled", true));

            var administration = scope.ServiceProvider.GetRequiredService<IUserAdministrationRepository>();
            await administration.EnsureAdministratorAsync(
                configuration["Bootstrap:AdminEmail"],
                cancellationToken
            );
        }
        catch (Exception exception) when (exception is not OperationCanceledException)
        {
            logger.LogError(
                "Instance settings initialization failed ({ExceptionType})",
                exception.GetType().Name
            );
        }
    }

    private async Task InitializeHodlerDatabaseAsync(CancellationToken cancellationToken)
    {
        using var scope = serviceProvider.CreateScope();

        var dbContexts = Assembly
            .GetAssembly(typeof(PortfolioDbContext))?
            .GetTypes()
            .Where(t => typeof(DbContext).IsAssignableFrom(t) && !t.IsAbstract)
            .Select(t => scope.ServiceProvider.GetRequiredService(t) as DbContext)
            .OfType<DbContext>()
            .ToList() ?? [];

        using var activity = _activitySource.StartActivity(ActivityKind.Client);

        if (dbContexts.Count == 0)
        {
            logger.LogWarning("No DbContext types were found to migrate.");
            return;
        }

        var sw = Stopwatch.StartNew();
        foreach (var dbContext in dbContexts)
        {
            var contextName = dbContext.GetType().Name;
            logger.LogInformation("Migrating database for context: ({ContextName})", contextName);

            var strategy = dbContext.Database.CreateExecutionStrategy();
            await strategy.ExecuteAsync(dbContext.Database.MigrateAsync, cancellationToken);

            logger.LogInformation("Database migration completed for context: ({ContextName})", contextName);
        }

        logger.LogInformation("Hodler Database initialization completed after ({ElapsedMilliseconds}ms)", sw.ElapsedMilliseconds);
    }

    /// <summary>
    /// A pending sync marker is process-local work. After a crash or restart, any surviving
    /// outbox request will mark the wallet pending again when the runner starts; clearing the
    /// markers here prevents a retired outbox row from leaving a wallet stuck in Syncing.
    /// </summary>
    private async Task ClearStalePendingSyncRequestsAsync(CancellationToken cancellationToken)
    {
        try
        {
            using var scope = serviceProvider.CreateScope();
            var portfolioDbContext = scope.ServiceProvider.GetRequiredService<PortfolioDbContext>();

            var cleared = await portfolioDbContext
                .BitcoinWallets.Where(wallet =>
                    wallet.SyncRequestedAt != null && wallet.SyncRequestedAt < _startedAt
                )
                .ExecuteUpdateAsync(
                    setters => setters.SetProperty(
                        wallet => wallet.SyncRequestedAt,
                        (DateTimeOffset?)null
                    ),
                    cancellationToken
                );

            if (cleared > 0)
            {
                logger.LogInformation(
                    "Cleared {Count} stale pending wallet sync marker(s) from the previous process.",
                    cleared
                );
            }
        }
        catch (Exception exception) when (exception is not OperationCanceledException)
        {
            logger.LogError(
                "Failed to clear stale wallet sync markers ({ExceptionType})",
                exception.GetType().Name
            );
        }
    }

    /// <summary>
    /// One-time upgrade of credentials written before encryption at rest existed
    /// and of values that still use a legacy encryption key. Idempotent: values
    /// already encrypted with the primary key are skipped.
    /// </summary>
    private async Task EncryptLegacyApiKeysAsync(CancellationToken cancellationToken)
    {
        try
        {
            using var scope = serviceProvider.CreateScope();

            var userDbContext = scope.ServiceProvider.GetRequiredService<UserDbContext>();
            var apiKeyEncryptionService = scope.ServiceProvider.GetRequiredService<IApiKeyEncryptionService>();

            var apiKeys = await userDbContext.ApiKeys.ToListAsync(cancellationToken);
            var changed = 0;

            foreach (var apiKey in apiKeys)
            {
                if (UpgradeCredential(apiKeyEncryptionService, apiKey.Value, out var value))
                {
                    apiKey.Value = value;
                    changed++;
                }

                if (!string.IsNullOrWhiteSpace(apiKey.Secret)
                    && UpgradeCredential(apiKeyEncryptionService, apiKey.Secret, out var secret))
                {
                    apiKey.Secret = secret;
                    changed++;
                }

                if (!string.IsNullOrWhiteSpace(apiKey.Passphrase)
                    && UpgradeCredential(apiKeyEncryptionService, apiKey.Passphrase, out var passphrase))
                {
                    apiKey.Passphrase = passphrase;
                    changed++;
                }
            }

            if (changed > 0)
            {
                await userDbContext.SaveChangesAsync(cancellationToken);
                logger.LogInformation(
                    "Encrypted or upgraded {Count} exchange API credential(s) at rest.", changed);
            }
        }
        catch (Exception e)
        {
            logger.LogError(
                "Error occurred while encrypting legacy exchange API credentials ({ExceptionType})",
                e.GetType().Name
            );
        }
    }

    private static bool UpgradeCredential(
        IApiKeyEncryptionService apiKeyEncryptionService,
        string current,
        out string upgraded
    )
    {
        upgraded = current;

        if (!apiKeyEncryptionService.IsEncrypted(current))
        {
            upgraded = apiKeyEncryptionService.Encrypt(current);
            return true;
        }

        // Already written with the primary key: nothing to do.
        if (apiKeyEncryptionService.TryDecryptWithPrimaryKey(current, out _))
            return false;

        // Written with a legacy fallback that is still configured. Re-encrypt with
        // the primary key so a future database password rotation cannot orphan it.
        if (apiKeyEncryptionService.TryDecrypt(current, out var plainText))
        {
            upgraded = apiKeyEncryptionService.Encrypt(plainText);
            return true;
        }

        // No configured key can read it; leave the row untouched for manual repair.
        return false;
    }

    private async Task InitializeBitcoinPricesAsync(CancellationToken cancellationToken)
    {
        try
        {
            using var scope = serviceProvider.CreateScope();

            var bitcoinPriceDbContext = scope.ServiceProvider.GetRequiredService<BitcoinPriceDbContext>();
            var bitcoinPriceSyncService = scope.ServiceProvider.GetRequiredService<IBitcoinPriceSyncService>();

            using var activity = _activitySource.StartActivity(ActivityKind.Client);

            var sw = Stopwatch.StartNew();

            await SeedBitcoinPricesAsync(scope.ServiceProvider, cancellationToken);

            var latestPrice = await bitcoinPriceDbContext
                .BitcoinPrices
                .Where(x => x.Currency == FiatCurrency.UsDollar.Id)
                .OrderByDescending(x => x.Date)
                .FirstOrDefaultAsync(cancellationToken);

            const int syncPeriodInYears = 10;
            var today = DateTime.UtcNow.ToDate();

            if (latestPrice == null)
                logger.LogInformation("No historical bitcoin price data available. Syncing prices of last {Years} years.", syncPeriodInYears);

            // Today's row is written from the current spot price on demand, so the first missing
            // day is the day after the newest stored one. Without the increment every restart
            // would download the last stored day again.
            var fromDate = latestPrice?.Date.AddDays(1) ?? today.AddYears(-syncPeriodInYears);

            if (fromDate > today)
            {
                logger.LogInformation("Bitcoin prices are already up to date.");
                return;
            }

            var bitcoinPrices = await bitcoinPriceSyncService
                .SyncMissingPricesAsync(FiatCurrency.UsDollar, fromDate, today, cancellationToken);

            if (bitcoinPrices.Count == 0)
            {
                logger.LogWarning(
                    "No bitcoin prices were synchronized between ({From}) and ({To}); the price source may be rate limited",
                    fromDate,
                    today
                );
                return;
            }

            logger.LogInformation(
                "Stored prices from ({From}) to ({To}) in USD.",
                bitcoinPrices.Min(x => x.Date),
                bitcoinPrices.Max(x => x.Date)
            );

            logger.LogInformation("Bitcoin prices sync completed after {Time}", sw.Elapsed);
        }
        catch (Exception e)
        {
            logger.LogError(
                "Error occurred while syncing bitcoin prices to database ({ExceptionType})",
                e.GetType().Name
            );
        }
    }

    /// <summary>
    /// Loads the embedded daily prices before the tail sync, so a fresh install starts with the
    /// full 2010+ history of every display currency. A failing seed must never block startup:
    /// the tail sync still fills the recent days from the keyless provider.
    /// </summary>
    private async Task SeedBitcoinPricesAsync(
        IServiceProvider scopeServiceProvider,
        CancellationToken cancellationToken
    )
    {
        try
        {
            var seedImporter = scopeServiceProvider.GetRequiredService<BitcoinPriceSeedImporter>();

            await seedImporter.ImportAsync(cancellationToken);
        }
        catch (Exception e) when (e is not OperationCanceledException)
        {
            logger.LogError(
                "Error occurred while seeding historical bitcoin prices ({ExceptionType})",
                e.GetType().Name
            );
        }
    }
}