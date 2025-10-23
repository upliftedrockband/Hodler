using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Users.Models;
using Mapster;

namespace Hodler.Application.Portfolios.Services.SyncWithExchange;

public class KrakenPortfolioSyncService : IPortfolioSyncService
{
    private const CryptoExchangeName ExchangeName = CryptoExchangeName.Kraken;
    private readonly IKrakenApiClient _krakenApiClient;
    private readonly IPortfolioQueryService _portfolioQueryService;
    private readonly IPortfolioRepository _portfolioRepository;

    public KrakenPortfolioSyncService(
        IKrakenApiClient krakenApiClient,
        IPortfolioQueryService portfolioQueryService,
        IPortfolioRepository portfolioRepository
    )
    {
        _krakenApiClient = krakenApiClient;
        _portfolioQueryService = portfolioQueryService;
        _portfolioRepository = portfolioRepository;
    }

    public async Task<IPortfolio> SyncWithExchangeAsync(
        UserId userId,
        CancellationToken cancellationToken
    )
    {
        var transactionInfos = await _krakenApiClient.GetTransactionsAsync(userId, cancellationToken);
        var portfolio = await _portfolioQueryService.FindPortfolioAsync(userId, cancellationToken);

        if (portfolio == null)
        {
            throw new InvalidOperationException($"No portfolio found for user {userId}");
        }

        if (!portfolio.IsConnectedExchangesConnected(ExchangeName))
        {
            portfolio = portfolio.ConnectExchange(ExchangeName);
        }

        var transactions = transactionInfos.Select(info => (portfolio.Id, info).Adapt<Transaction>());
        var syncResult = portfolio.SyncTransactions(transactions, ExchangeName);

        if (syncResult.Changed)
        {
            await _portfolioRepository.StoreAsync(syncResult.CurrentState, cancellationToken);
        }

        return syncResult.CurrentState;
    }
}