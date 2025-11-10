using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Users.Models;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.NotImplemented;

/// <summary>
/// Placeholder API client for exchanges that don't have a specific implementation yet.
/// This allows the system to recognize the exchange while providing a clear message
/// that the implementation is pending.
/// </summary>
public class NotImplementedExchangeApiClient : ICryptoExchangeApiClient
{
    private readonly CryptoExchangeName _exchangeName;

    public NotImplementedExchangeApiClient(CryptoExchangeName exchangeName)
    {
        _exchangeName = exchangeName;
    }

    public Task<IReadOnlyCollection<TransactionInfo>> GetTransactionsAsync(
        UserId userId,
        CancellationToken cancellationToken
    )
    {
        throw new NotImplementedException(
            $"The {_exchangeName} exchange is recognized but does not have a transaction sync implementation yet. " +
            $"To add support, create a new API client implementation in " +
            $"Hodler.Integration.ExternalApis/Portfolios/SyncWithExchange/{_exchangeName}/ " +
            $"following the pattern used by Kraken and BitPanda."
        );
    }
}
