using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.CryptoExchanges.Ports.CryptoExchangeApis;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Users.Models;

namespace Hodler.Application.Portfolios.Services.SyncWithExchange;

public class PortfolioSyncServiceBase : IPortfolioSyncService
{
    private readonly CryptoExchangeName _exchangeName;
    private readonly IHistoricalBitcoinPriceProvider _historicalBitcoinPriceProvider;
    private readonly IPortfolioQueryService _portfolioQueryService;
    private readonly IPortfolioRepository _portfolioRepository;
    private readonly ISyncTransactionsApiClient _syncTransactionsApiClient;

    protected PortfolioSyncServiceBase(
        ISyncTransactionsApiClient syncTransactionsApiClient,
        IPortfolioQueryService portfolioQueryService,
        IPortfolioRepository portfolioRepository,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        CryptoExchangeName exchangeName
    )
    {
        _syncTransactionsApiClient = syncTransactionsApiClient;
        _portfolioQueryService = portfolioQueryService;
        _portfolioRepository = portfolioRepository;
        _historicalBitcoinPriceProvider = historicalBitcoinPriceProvider;
        _exchangeName = exchangeName;
    }

    public async Task<IPortfolio> SyncWithExchangeAsync(
        UserId userId,
        CancellationToken cancellationToken = default
    )
    {
        var transactionInfos = await _syncTransactionsApiClient.GetTransactionsAsync(userId, cancellationToken);
        var portfolio = await _portfolioQueryService.FindPortfolioAsync(userId, cancellationToken);

        if (portfolio == null)
        {
            throw new InvalidOperationException($"No portfolio found for user {userId}");
        }

        if (!portfolio.IsConnectedExchangesConnected(_exchangeName))
        {
            portfolio = portfolio.ConnectExchange(_exchangeName);
        }

        var transactions = new List<Transaction>();

        foreach (var transactionInfo in transactionInfos)
        {
            var transaction = await Transaction.CreateAsync(portfolio.Id, transactionInfo, _historicalBitcoinPriceProvider, cancellationToken);
            transactions.Add(transaction);
        }

        var syncResult = portfolio.SyncTransactions(transactions, _exchangeName);

        if (syncResult.Changed)
        {
            await _portfolioRepository.StoreAsync(syncResult.CurrentState, cancellationToken);
        }

        return syncResult.CurrentState;
    }
}