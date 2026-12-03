using System.Text.Json.Serialization;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Portfolios.Events;

public class PortfolioDisplayCurrencyChanged : DomainEventBase, IQueuedDomainEvent
{
    public Guid PortfolioIdValue { get; }
    public int NewDisplayCurrencyId { get; }

    [JsonIgnore]
    public PortfolioId PortfolioId => new(PortfolioIdValue);

    [JsonIgnore]
    public FiatCurrency NewDisplayCurrency => FiatCurrency.GetById(NewDisplayCurrencyId);

    [JsonConstructor]
    public PortfolioDisplayCurrencyChanged(
        Guid portfolioIdValue,
        int newDisplayCurrencyId,
        DateTimeOffset occuredOn
    ) : base(occuredOn)
    {
        PortfolioIdValue = portfolioIdValue;
        NewDisplayCurrencyId = newDisplayCurrencyId;
    }

    public PortfolioDisplayCurrencyChanged(
        PortfolioId portfolioId,
        FiatCurrency newDisplayCurrency,
        DateTimeOffset? occurredOn = null
    ) : base(occurredOn)
    {
        PortfolioIdValue = portfolioId.Value;
        NewDisplayCurrencyId = newDisplayCurrency.Id;
    }
}