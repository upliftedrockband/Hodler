using Hodler.Domain.CryptoExchanges.Models;

namespace Hodler.Domain.Portfolios.Models.ConnectedExchanges;

public class ConnectedExchange : IConnectedExchange
{
    public ConnectedExchange(
        ConnectedExchangeId id,
        PortfolioId portfolioId,
        CryptoExchangeName exchangeName,
        DateTimeOffset connectedSince,
        DateTimeOffset? lastSynced = null
    )
    {
        ArgumentNullException.ThrowIfNull(id);
        ArgumentNullException.ThrowIfNull(portfolioId);

        Id = id;
        PortfolioId = portfolioId;
        ExchangeName = exchangeName;
        ConnectedSince = connectedSince;
        LastSynced = lastSynced ?? DateTimeOffset.UtcNow;
    }

    public ConnectedExchangeId Id { get; }
    public PortfolioId PortfolioId { get; }
    public CryptoExchangeName ExchangeName { get; }
    public DateTimeOffset ConnectedSince { get; }
    public DateTimeOffset? LastSynced { get; }


    public IConnectedExchange UpdateLastSynced(DateTimeOffset syncedAt) =>
        new ConnectedExchange(
            Id,
            PortfolioId,
            ExchangeName,
            ConnectedSince,
            syncedAt
        );

    public static IConnectedExchange Create(
        PortfolioId portfolioId,
        CryptoExchangeName exchangeName
    ) =>
        new ConnectedExchange(
            new ConnectedExchangeId(Guid.NewGuid()),
            portfolioId,
            exchangeName,
            DateTimeOffset.UtcNow
        );
}