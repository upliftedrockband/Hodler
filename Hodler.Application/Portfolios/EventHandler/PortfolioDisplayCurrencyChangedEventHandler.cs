using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Events;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Events;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.EventHandler;

/// <summary>
/// Re-values a portfolio's transactions after its display currency changed. The work calls external
/// price providers and depends on the number of transactions, so it runs asynchronously off the
/// domain event rather than inside the command that requested the change.
/// </summary>
public class PortfolioDisplayCurrencyChangedEventHandler : IDomainEventHandler<PortfolioDisplayCurrencyChanged>
{
    private readonly IHistoricalBitcoinPriceProvider _historicalBitcoinPriceProvider;
    private readonly ILogger<PortfolioDisplayCurrencyChangedEventHandler> _logger;
    private readonly IPortfolioRepository _portfolioRepository;
    private readonly IPortfolioSummaryBroadcaster _portfolioSummaryBroadcaster;

    public PortfolioDisplayCurrencyChangedEventHandler(
        IPortfolioRepository portfolioRepository,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        IPortfolioSummaryBroadcaster portfolioSummaryBroadcaster,
        ILogger<PortfolioDisplayCurrencyChangedEventHandler> logger
    )
    {
        _portfolioRepository = portfolioRepository;
        _historicalBitcoinPriceProvider = historicalBitcoinPriceProvider;
        _portfolioSummaryBroadcaster = portfolioSummaryBroadcaster;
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

        var result = await portfolio.RecalculateDisplayCurrencyAsync(
            _historicalBitcoinPriceProvider,
            cancellationToken
        );

        if (!result.IsSuccess)
        {
            _logger.LogInformation(
                "No transactions to re-value for portfolio {PortfolioId} to display currency {Currency}",
                portfolioId, newDisplayCurrency.Ticker);
            return;
        }

        await _portfolioRepository.StoreAsync(portfolio, cancellationToken);

        await _portfolioSummaryBroadcaster.PushWalletsUpdatedAsync(portfolioId, cancellationToken);

        await _portfolioSummaryBroadcaster.PushPortfolioSummaryAsync(portfolioId, cancellationToken);

        _logger.LogInformation(
            "Successfully updated transactions for portfolio {PortfolioId} to display currency {Currency}",
            portfolioId, newDisplayCurrency.Ticker);
    }
}
