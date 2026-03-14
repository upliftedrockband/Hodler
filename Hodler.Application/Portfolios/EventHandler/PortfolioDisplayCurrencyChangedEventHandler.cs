using Corz.Extensions.DateTime;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Events;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Models;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.EventHandler;

public class PortfolioDisplayCurrencyChangedEventHandler : IDomainEventHandler<PortfolioDisplayCurrencyChanged>
{
    private readonly IHistoricalBitcoinPriceProvider _historicalBitcoinPriceProvider;
    private readonly ILogger<PortfolioDisplayCurrencyChangedEventHandler> _logger;
    private readonly IPortfolioRepository _portfolioRepository;

    public PortfolioDisplayCurrencyChangedEventHandler(
        IPortfolioRepository portfolioRepository,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        ILogger<PortfolioDisplayCurrencyChangedEventHandler> logger
    )
    {
        _portfolioRepository = portfolioRepository;
        _historicalBitcoinPriceProvider = historicalBitcoinPriceProvider;
        _logger = logger;
    }

    public async Task HandleAsync(
        PortfolioDisplayCurrencyChanged domainEvent,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(domainEvent);

        var portfolioId = domainEvent.PortfolioId;
        var newDisplayCurrency = domainEvent.NewDisplayCurrency;

        _logger.LogInformation(
            "Handling PortfolioDisplayCurrencyChanged for portfolio {PortfolioId} to {Currency}",
            portfolioId, newDisplayCurrency.Ticker);

        var portfolio = await _portfolioRepository.FindByAsync(portfolioId, cancellationToken);

        if (portfolio is null)
        {
            _logger.LogWarning(
                "Portfolio {PortfolioId} not found while handling display currency change",
                portfolioId);
            return;
        }

        var nonRemovedTransactions = portfolio.ManualTransactions.NonRemovedTransactions;

        if (nonRemovedTransactions.Count == 0)
        {
            _logger.LogInformation("No transactions to update for portfolio {PortfolioId}", portfolioId);
            return;
        }

        // Batch-fetch historical prices for the entire date range in the new display currency
        var transactionDates = nonRemovedTransactions
            .Select(t => t.Timestamp.ToDate())
            .ToList();

        var minDate = transactionDates.Min();
        var maxDate = transactionDates.Max();

        var historicalPrices = await _historicalBitcoinPriceProvider
            .GetHistoricalPriceOfDateIntervalAsync(newDisplayCurrency, minDate, maxDate, cancellationToken);

        // Update all transactions with the new display currency amount (idempotent)
        var updatedTransactions = new List<Transaction>();

        foreach (var transaction in portfolio.ManualTransactions)
        {
            if (transaction.IsRemoved)
            {
                updatedTransactions.Add(transaction);
                continue;
            }

            var transactionDate = transaction.Timestamp.ToDate();

            if (!historicalPrices.TryGetValue(transactionDate, out var btcPriceOnDate))
            {
                // Fallback: fetch individual date if batch didn't contain it
                btcPriceOnDate = await _historicalBitcoinPriceProvider
                    .GetHistoricalPriceOnDateAsync(newDisplayCurrency, transactionDate, cancellationToken);
            }

            var newFiatAmountInDisplayCurrency = new FiatAmount(
                transaction.BtcAmount * btcPriceOnDate.Price.Amount,
                newDisplayCurrency
            );

            updatedTransactions.Add(transaction with
            {
                FiatAmountInDisplayCurrency = newFiatAmountInDisplayCurrency
            });
        }

        // Rebuild with updated transactions and persist
        var updatedManualTransactions = new ManualTransactions(updatedTransactions);

        // Use reflection or a domain method to set the updated transactions
        // Since Portfolio exposes ManualTransactions as settable internally, we reconstruct
        var updatedPortfolio = new Portfolio(
            portfolio.Id,
            updatedManualTransactions,
            portfolio.UserId,
            portfolio.DisplayCurrency,
            portfolio.BitcoinWallets,
            portfolio.ConnectedExchanges
        );

        await _portfolioRepository.StoreAsync(updatedPortfolio, cancellationToken);

        _logger.LogInformation(
            "Successfully updated {Count} transactions for portfolio {PortfolioId} to display currency {Currency}",
            nonRemovedTransactions.Count, portfolioId, newDisplayCurrency.Ticker);
    }
}