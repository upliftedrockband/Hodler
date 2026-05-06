using Hodler.Application.Portfolios.Backup;
using Hodler.Application.Portfolios.Commands.AddTransaction;
using Hodler.Application.Portfolios.Commands.ModifyTransaction;
using Hodler.Application.Portfolios.Commands.RemoveTransaction;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Shared.Results;
using Hodler.Domain.Users.Models;

namespace Hodler.Application.Portfolios.Services;

public class PortfolioCommandService : IPortfolioCommandService
{
    private readonly IHistoricalBitcoinPriceProvider _historicalBitcoinPriceProvider;
    private readonly IPortfolioQueryService _portfolioQueryService;
    private readonly IPortfolioRepository _portfolioRepository;

    public PortfolioCommandService(
        IPortfolioQueryService portfolioQueryService,
        IPortfolioRepository portfolioRepository,
        IHistoricalBitcoinPriceProvider historicalBitcoinPriceProvider
    )
    {
        _portfolioQueryService = portfolioQueryService;
        _portfolioRepository = portfolioRepository;
        _historicalBitcoinPriceProvider = historicalBitcoinPriceProvider;
    }

    public async Task<IResult> AddTransactionAsync(
        AddTransactionCommand request,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(request);

        var portfolio = await _portfolioQueryService
            .FindPortfolioAsync(request.UserId, cancellationToken);

        if (portfolio is null)
            return new FailureResult(new NoPortfolioFoundForUserFailure(request.UserId));

        var result = await portfolio.AddTransactionAsync(
            _historicalBitcoinPriceProvider,
            request.Type,
            request.Timestamp,
            request.Price,
            request.Amount,
            request.TransactionSource,
            cancellationToken
        );

        if (result.IsSuccess)
            await _portfolioRepository.StoreAsync(portfolio, cancellationToken);

        return result;
    }

    public async Task<IResult> RemoveTransactionAsync(RemoveTransactionCommand request, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(request);

        var portfolio = await _portfolioQueryService
            .FindPortfolioAsync(request.UserId, cancellationToken);

        if (portfolio is null)
            return new FailureResult(new NoPortfolioFoundForUserFailure(request.UserId));

        var result = portfolio.RemoveTransaction(request.TransactionId);

        if (result.IsSuccess)
            await _portfolioRepository.StoreAsync(portfolio, cancellationToken);

        return result;
    }

    public async Task<IResult> ModifyTransactionAsync(ModifyTransactionCommand request, CancellationToken cancellationToken = default)
    {
        var portfolio = await _portfolioQueryService
            .FindPortfolioAsync(request.UserId, cancellationToken);

        if (portfolio is null)
            return new FailureResult(new NoPortfolioFoundForUserFailure(request.UserId));

        var result = await portfolio.ModifyTransactionAsync(
            _historicalBitcoinPriceProvider,
            request.TransactionId,
            request.Type,
            request.Timestamp,
            request.Price,
            request.Amount,
            request.TransactionSource,
            cancellationToken
        );

        if (result.IsSuccess)
            await _portfolioRepository.StoreAsync(portfolio, cancellationToken);

        return !result.IsSuccess && result.Failures.First() is TransactionAlreadyExistsFailure
            ? new SuccessResult()
            : result;
    }

    public async Task<IResult> ImportTransactionsAsync(
        UserId userId,
        IReadOnlyCollection<BackupTransactionDto> transactions,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(userId);
        ArgumentNullException.ThrowIfNull(transactions);

        var portfolio = await _portfolioQueryService.FindOrCreatePortfolioAsync(userId, cancellationToken);

        foreach (var dto in transactions)
        {
            var fiatAmount = new FiatAmount(dto.FiatAmountInUsd, FiatCurrency.UsDollar);
            var btcAmount = new BitcoinAmount(dto.BtcAmount);

            ITransactionSource source = dto.Source?.Type switch
            {
                TransactionSourceType.Wallet => TransactionSource.FromWallet(
                    string.IsNullOrWhiteSpace(dto.Source.Identifier)
                        ? null
                        : new BitcoinWalletId(Guid.Parse(dto.Source.Identifier)),
                    dto.Source.Name
                ),
                TransactionSourceType.CryptoExchange => TransactionSource.FromExchange(
                    string.IsNullOrWhiteSpace(dto.Source.Identifier)
                        ? null
                        : (CryptoExchangeName)int.Parse(dto.Source.Identifier),
                    dto.Source.Name
                ),
                _ => TransactionSource.Unknown
            };

            // Silently skip duplicate transactions during import
            await portfolio.AddTransactionAsync(
                _historicalBitcoinPriceProvider,
                dto.Type,
                dto.Timestamp,
                fiatAmount,
                btcAmount,
                source,
                cancellationToken
            );
        }

        await _portfolioRepository.StoreAsync(portfolio, cancellationToken);

        return new SuccessResult();
    }
}