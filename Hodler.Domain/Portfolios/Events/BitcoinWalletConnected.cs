using System.Text.Json.Serialization;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Shared.Events;

namespace Hodler.Domain.Portfolios.Events;

/// <summary>
/// Raised after a wallet and its addresses are persisted. The handler imports the
/// complete on-chain history asynchronously through the outbox processor.
/// </summary>
public class BitcoinWalletConnected : DomainEventBase, IQueuedDomainEvent
{
    public Guid PortfolioIdValue { get; }
    public Guid BitcoinWalletIdValue { get; }

    [JsonIgnore]
    public PortfolioId PortfolioId => new(PortfolioIdValue);

    [JsonIgnore]
    public BitcoinWalletId BitcoinWalletId => new(BitcoinWalletIdValue);

    [JsonConstructor]
    public BitcoinWalletConnected(
        Guid portfolioIdValue,
        Guid bitcoinWalletIdValue,
        DateTimeOffset occuredOn
    ) : base(occuredOn)
    {
        PortfolioIdValue = portfolioIdValue;
        BitcoinWalletIdValue = bitcoinWalletIdValue;
    }

    public BitcoinWalletConnected(
        PortfolioId portfolioId,
        BitcoinWalletId bitcoinWalletId,
        DateTimeOffset? occurredOn = null
    ) : base(occurredOn)
    {
        PortfolioIdValue = portfolioId.Value;
        BitcoinWalletIdValue = bitcoinWalletId.Value;
    }
}
