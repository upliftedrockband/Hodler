namespace Hodler.Integration.Repositories.Portfolios.Entities;

public class ConnectedExchange : Entity
{
    public Guid ConnectedExchangeId { get; set; }
    public Guid PortfolioId { get; set; }
    public int ExchangeNameId { get; set; }
    public DateTimeOffset ConnectedSince { get; set; }
    public DateTimeOffset? LastSynced { get; set; }

    public virtual Portfolio Portfolio { get; set; } = null!;
}