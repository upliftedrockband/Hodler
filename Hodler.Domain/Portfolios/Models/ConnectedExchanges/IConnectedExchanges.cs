using Hodler.Domain.CryptoExchanges.Models;

namespace Hodler.Domain.Portfolios.Models.ConnectedExchanges;

public interface IConnectedExchanges : IReadOnlyCollection<IConnectedExchange>
{
    IConnectedExchanges ConnectExchange(PortfolioId portfolioId, CryptoExchangeName exchangeName);
    IConnectedExchanges DisconnectExchange(CryptoExchangeName exchangeName);
    IConnectedExchanges UpdateLastSynced(CryptoExchangeName exchangeName, DateTimeOffset syncedAt);
    bool IsConnected(CryptoExchangeName exchangeName);
    IConnectedExchange? FindByExchangeName(CryptoExchangeName exchangeName);
}