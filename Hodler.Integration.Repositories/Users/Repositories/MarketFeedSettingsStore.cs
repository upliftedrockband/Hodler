using Hodler.Domain.Shared.Ports;
using Hodler.Integration.Repositories.Users.Context;
using Hodler.Integration.Repositories.Users.Entities;
using Microsoft.EntityFrameworkCore;

namespace Hodler.Integration.Repositories.Users.Repositories;

internal sealed class MarketFeedSettingsStore(UserDbContext dbContext) : IMarketFeedSettingsStore
{
    public async Task<bool?> GetStoredMarketFeedsEnabledAsync(CancellationToken cancellationToken)
    {
        var settings = await dbContext.InstanceSettings
            .AsNoTracking()
            .FirstOrDefaultAsync(row => row.Id == InstanceSettings.SingletonId, cancellationToken);

        return settings?.MarketFeedsEnabled;
    }

    public async Task SaveMarketFeedsEnabledAsync(bool enabled, CancellationToken cancellationToken)
    {
        var settings = await dbContext.InstanceSettings
            .FirstOrDefaultAsync(row => row.Id == InstanceSettings.SingletonId, cancellationToken);

        if (settings is null)
        {
            settings = new InstanceSettings();
            await dbContext.InstanceSettings.AddAsync(settings, cancellationToken);
        }

        settings.MarketFeedsEnabled = enabled;
        await dbContext.SaveChangesAsync(cancellationToken);
    }
}
