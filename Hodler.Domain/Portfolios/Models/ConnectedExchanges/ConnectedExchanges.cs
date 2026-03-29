using System.Collections.ObjectModel;
using Hodler.Domain.CryptoExchanges.Models;
using ZLinq;

namespace Hodler.Domain.Portfolios.Models.ConnectedExchanges;

public class ConnectedExchanges : ReadOnlyCollection<IConnectedExchange>, IConnectedExchanges
{
    public ConnectedExchanges(IList<IConnectedExchange> list) : base(EnsureIsValid(list))
    {

    }

    public IConnectedExchanges ConnectExchange(PortfolioId portfolioId, CryptoExchangeName exchangeName)
    {
        if (IsConnected(exchangeName))
            return this;

        var newExchange = ConnectedExchange.Create(portfolioId, exchangeName);
        var updatedExchanges = Items.Append(newExchange).ToList();

        return new ConnectedExchanges(updatedExchanges);
    }

    public IConnectedExchanges DisconnectExchange(CryptoExchangeName exchangeName)
    {
        if (!IsConnected(exchangeName))
            return this;

        var updatedExchanges = Items
            .Where(e => e.ExchangeName != exchangeName)
            .ToList();

        return new ConnectedExchanges(updatedExchanges);
    }

    public IConnectedExchanges UpdateLastSynced(CryptoExchangeName exchangeName, DateTimeOffset syncedAt)
    {
        var exchange = FindByExchangeName(exchangeName);
        if (exchange == null)
            return this;

        var updatedExchange = exchange.UpdateLastSynced(syncedAt);
        var updatedExchanges = Items
            .Where(e => e.ExchangeName != exchangeName)
            .Append(updatedExchange)
            .ToList();

        return new ConnectedExchanges(updatedExchanges);
    }

    public bool IsConnected(CryptoExchangeName exchangeName) =>
        Items
            .AsValueEnumerable()
            .Any(e => e.ExchangeName == exchangeName);

    public IConnectedExchange? FindByExchangeName(CryptoExchangeName exchangeName) =>
        Items
            .AsValueEnumerable()
            .FirstOrDefault(e => e.ExchangeName == exchangeName);

    private static IList<IConnectedExchange> EnsureIsValid(IList<IConnectedExchange> connectedExchanges)
    {
        EnsureNoDuplicates(connectedExchanges);

        return connectedExchanges;
    }

    private static void EnsureNoDuplicates(IList<IConnectedExchange> connectedExchanges)
    {
        var duplicateExchanges = connectedExchanges
            .AsValueEnumerable()
            .GroupBy(e => e.ExchangeName)
            .Where(g => g.Count() > 1)
            .Select(g => g.Key)
            .ToList();

        if (duplicateExchanges.Count == 0)
            return;

        var duplicateNames = string.Join(", ", duplicateExchanges);
        throw new ArgumentException($"Duplicate connected exchanges found: {duplicateNames}");
    }
}