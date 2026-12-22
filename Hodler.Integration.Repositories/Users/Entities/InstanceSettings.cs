namespace Hodler.Integration.Repositories.Users.Entities;

/// <summary>Instance-wide settings an administrator can change at runtime. Single row (Id = 1).</summary>
public class InstanceSettings
{
    public const int SingletonId = 1;

    public int Id { get; set; } = SingletonId;

    /// <summary>Whether the optional news and fear-and-greed feeds are shown and contacted.</summary>
    public bool MarketFeedsEnabled { get; set; } = true;
}
