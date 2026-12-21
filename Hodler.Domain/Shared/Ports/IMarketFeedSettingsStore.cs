namespace Hodler.Domain.Shared.Ports;

/// <summary>Persists the administrator's choice for the optional third-party market feeds.</summary>
public interface IMarketFeedSettingsStore
{
    /// <summary>The stored choice, or null when an administrator never changed it.</summary>
    Task<bool?> GetStoredMarketFeedsEnabledAsync(CancellationToken cancellationToken);

    Task SaveMarketFeedsEnabledAsync(bool enabled, CancellationToken cancellationToken);
}
