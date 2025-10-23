using Hodler.Domain.CryptoExchanges.Models;

namespace Hodler.Domain.Portfolios.Models.ConnectedExchanges;

public interface IConnectedExchange
{
    ConnectedExchangeId Id { get; }
    PortfolioId PortfolioId { get; }
    CryptoExchangeName ExchangeName { get; }
    DateTimeOffset ConnectedSince { get; }
    DateTimeOffset? LastSynced { get; }

    IConnectedExchange UpdateLastSynced(DateTimeOffset syncedAt);
}