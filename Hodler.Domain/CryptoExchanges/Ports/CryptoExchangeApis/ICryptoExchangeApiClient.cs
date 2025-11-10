using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Users.Models;

namespace Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;

/// <summary>
/// Generic interface for crypto exchange API clients.
/// Provides a unified way to retrieve transaction history from various exchanges.
/// </summary>
public interface ICryptoExchangeApiClient
{
    /// <summary>
    /// Retrieves the transaction history for a user from the exchange.
    /// </summary>
    /// <param name="userId">The user identifier</param>
    /// <param name="cancellationToken">Cancellation token</param>
    /// <returns>A collection of transaction information</returns>
    Task<IReadOnlyCollection<TransactionInfo>> GetTransactionsAsync(UserId userId, CancellationToken cancellationToken);
}
