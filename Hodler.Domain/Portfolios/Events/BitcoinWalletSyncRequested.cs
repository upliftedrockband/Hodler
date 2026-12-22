using System.Text.Json.Serialization;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Shared.Events;

namespace Hodler.Domain.Portfolios.Events;

/// <summary>
/// Queued when a user asks to retry a wallet sync. The import runs in the outbox processor so a
/// long blockchain fetch never holds a command transaction or an HTTP request open.
/// </summary>
public class BitcoinWalletSyncRequested : DomainEventBase, IQueuedDomainEvent
{
    public Guid PortfolioIdValue { get; }
    public Guid BitcoinWalletIdValue { get; }

    [JsonIgnore]
    public PortfolioId PortfolioId => new(PortfolioIdValue);

    [JsonIgnore]
    public BitcoinWalletId BitcoinWalletId => new(BitcoinWalletIdValue);

    [JsonConstructor]
    public BitcoinWalletSyncRequested(
        Guid portfolioIdValue,
        Guid bitcoinWalletIdValue,
        DateTimeOffset occuredOn
    ) : base(occuredOn)
    {
        PortfolioIdValue = portfolioIdValue;
        BitcoinWalletIdValue = bitcoinWalletIdValue;
    }

    public BitcoinWalletSyncRequested(
        PortfolioId portfolioId,
        BitcoinWalletId bitcoinWalletId,
        DateTimeOffset? occurredOn = null
    ) : base(occurredOn)
    {
        PortfolioIdValue = portfolioId.Value;
        BitcoinWalletIdValue = bitcoinWalletId.Value;
    }
}
