using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Users.Models;
using Mapster;

namespace Hodler.Application.Portfolios.Services.SyncWithExchange;

/// <summary>
/// Generic portfolio synchronization service for crypto exchanges.
/// This service can work with any exchange that has a compatible API client implementation.
/// </summary>
public class GenericPortfolioSyncService : IPortfolioSyncService
{
    private readonly CryptoExchangeName _exchangeName;
    private readonly ICryptoExchangeApiClient _apiClient;
    private readonly IPortfolioQueryService _portfolioQueryService;
    private readonly IPortfolioRepository _portfolioRepository;

    public GenericPortfolioSyncService(
        CryptoExchangeName exchangeName,
        ICryptoExchangeApiClient apiClient,
        IPortfolioQueryService portfolioQueryService,
        IPortfolioRepository portfolioRepository
    )
    {
        _exchangeName = exchangeName;
        _apiClient = apiClient;
        _portfolioQueryService = portfolioQueryService;
        _portfolioRepository = portfolioRepository;
    }

    public async Task<IPortfolio> SyncWithExchangeAsync(
        UserId userId,
        CancellationToken cancellationToken = default
    )
    {
        var transactionInfos = await _apiClient.GetTransactionsAsync(userId, cancellationToken);
        var portfolio = await _portfolioQueryService.FindPortfolioAsync(userId, cancellationToken);

        if (portfolio == null)
        {
            throw new InvalidOperationException($"No portfolio found for user {userId}");
        }

        if (!portfolio.IsConnectedExchangesConnected(_exchangeName))
        {
            portfolio = portfolio.ConnectExchange(_exchangeName);
        }

        var transactions = transactionInfos
            .Select(info => (portfolio.Id, info).Adapt<Transaction>());

        var syncResult = portfolio.SyncTransactions(transactions, _exchangeName);

        if (syncResult.Changed)
        {
            await _portfolioRepository.StoreAsync(syncResult.CurrentState, cancellationToken);
        }

        return syncResult.CurrentState;
    }
}
