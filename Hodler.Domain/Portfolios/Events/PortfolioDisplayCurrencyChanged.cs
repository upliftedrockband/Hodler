using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Models;

namespace Hodler.Domain.Portfolios.Events;

public class PortfolioDisplayCurrencyChanged : DomainEventBase
{
    public FiatCurrency NewDisplayCurrency { get; }

    public PortfolioDisplayCurrencyChanged(
        FiatCurrency newDisplayCurrency,
        DateTimeOffset? occurredOn = null
    ) : base(occurredOn)
    {
        NewDisplayCurrency = newDisplayCurrency;
    }
}
