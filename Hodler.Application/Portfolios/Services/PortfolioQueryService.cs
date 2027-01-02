using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.ConnectedExchanges;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Users.Models;
using Microsoft.Extensions.Internal;

namespace Hodler.Application.Portfolios.Services;

internal class PortfolioQueryService : IPortfolioQueryService
{
    private readonly ICurrentBitcoinPriceProvider _currentBitcoinPriceProvider;
    private readonly IHistoricalBitcoinPriceProvider _historicalBitcoinPriceProvider;
    private readonly IPortfolioRepository _portfolioRepository;
    private readonly ISystemClock _systemClock;

    public PortfolioQueryService(
        IPortfolioRepository portfolioRepository,
        ICurrentBitcoinPriceProvider currentBitcoinPriceProvider,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider,
        ISystemClock systemClock
    )
    {
        _portfolioRepository = portfolioRepository;
        _currentBitcoinPriceProvider = currentBitcoinPriceProvider;
        _historicalBitcoinPriceProvider = historicalBitcoinPriceProvider;
        _systemClock = systemClock;
    }


    public async Task<PortfolioSummaryInfo> GetPortfolioSummaryAsync(UserId userId, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(userId);

        var portfolio = await FindOrCreatePortfolioAsync(userId, cancellationToken);

        var summary = await portfolio.GetSummaryReportAsync(_currentBitcoinPriceProvider, cancellationToken);

        return summary;
    }

    public async Task<PortfolioSummaryInfo?> GetPortfolioSummaryAsync(PortfolioId portfolioId, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(portfolioId);

        var portfolio = await _portfolioRepository.FindByAsync(portfolioId, cancellationToken);

        if (portfolio is null)
            return null;

        return await portfolio.GetSummaryReportAsync(_currentBitcoinPriceProvider, cancellationToken);
    }

    public async Task<PortfolioSummaryInfo?> GetPortfolioSummaryAsync(
        PortfolioId portfolioId,
        IFiatAmountCatalog priceCatalog,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(portfolioId);
        ArgumentNullException.ThrowIfNull(priceCatalog);

        var portfolio = await _portfolioRepository.FindByAsync(portfolioId, cancellationToken);

        if (portfolio is null)
            return null;

        var currentBitcoinPrice = priceCatalog.GetPrice(portfolio.DisplayCurrency);
        return portfolio.GetSummaryReport(currentBitcoinPrice);
    }

    public async Task<PortfolioValueChartInfo> CalculatePortfolioValueChartAsync(
        UserId userId,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(userId);

        var portfolio = await FindPortfolioAsync(userId, cancellationToken);

        if (portfolio == null)
        {
            throw new InvalidOperationException("No portfolio found");
        }

        var chart = await portfolio
            .CalculatePortfolioValueChartAsync(
                _historicalBitcoinPriceProvider,
                _systemClock,
                cancellationToken
            );

        var portfolioSummaryInfo = await portfolio
            .GetSummaryReportAsync(
                _currentBitcoinPriceProvider,
                cancellationToken
            );

        var chartInfo = new PortfolioValueChartInfo(
            chart,
            portfolioSummaryInfo.PortfolioValue,
            portfolioSummaryInfo.FiatReturnOnInvestmentPercentage,
            portfolio.CalculateYearlyPerformance(chart)
        );

        return chartInfo;
    }

    public async Task<IPortfolio> FindOrCreatePortfolioAsync(
        UserId userId,
        CancellationToken cancellationToken = default
    )
    {
        var portfolio = await FindPortfolioAsync(userId, cancellationToken);

        if (portfolio is not null)
            return portfolio;

        portfolio = Portfolio.CreateNew(userId);

        try
        {
            await _portfolioRepository.StoreAsync(portfolio, cancellationToken);
            return portfolio;
        }
        catch (DuplicatePortfolioException)
        {
            // Another request created the user's portfolio concurrently; use the
            // committed row instead of surfacing a conflict on first sign-in.
            var existing = await _portfolioRepository.FindByAsync(userId, cancellationToken);
            if (existing is not null)
                return existing;

            throw;
        }
    }

    public async Task<IPortfolio?> FindPortfolioAsync(
        UserId userId,
        CancellationToken cancellationToken = default
    )
    {
        var portfolio = await _portfolioRepository.FindByAsync(userId, cancellationToken);

        return portfolio;
    }

    public async Task<IReadOnlyCollection<IBitcoinWallet>> RetrieveBitcoinWalletsAsync(
        UserId userId,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(userId);

        var portfolio = await _portfolioRepository.FindByAsync(userId, cancellationToken);
        return portfolio?.BitcoinWallets ?? new BitcoinWallets([]);
    }

    public async Task<IReadOnlyCollection<IConnectedExchange>> RetrieveConnectedExchangesAsync(
        UserId userId,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(userId);

        var portfolio = await _portfolioRepository.FindByAsync(userId, cancellationToken);
        return portfolio?.ConnectedExchanges ?? new ConnectedExchanges([]);
    }
}