using Hodler.Application.Portfolios.Backup;
using Hodler.Application.Portfolios.Commands.AddTransaction;
using Hodler.Application.Portfolios.Commands.ModifyTransaction;
using Hodler.Application.Portfolios.Commands.RemoveTransaction;
using Hodler.Application.Portfolios.Commands.UpdateTransactionNote;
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
            request.TransactionSource ?? TransactionSource.Unknown,
            cancellationToken,
            note: request.Note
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
            cancellationToken,
            note: request.Note
        );

        if (result.IsSuccess)
            await _portfolioRepository.StoreAsync(portfolio, cancellationToken);

        return !result.IsSuccess && result.Failures.First() is TransactionAlreadyExistsFailure
            ? new SuccessResult()
            : result;
    }

    public async Task<IResult> UpdateTransactionNoteAsync(
        UpdateTransactionNoteCommand request,
        CancellationToken cancellationToken = default
    )
    {
        ArgumentNullException.ThrowIfNull(request);

        var portfolio = await _portfolioQueryService
            .FindPortfolioAsync(request.UserId, cancellationToken);

        if (portfolio is null)
            return new FailureResult(new NoPortfolioFoundForUserFailure(request.UserId));

        var result = portfolio.UpdateTransactionNote(request.TransactionId, request.Note);

        if (result.IsSuccess)
            await _portfolioRepository.StoreAsync(portfolio, cancellationToken);

        return result;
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

        var restoredTransactions = new List<Transaction>();

        foreach (var dto in transactions)
        {
            var id = dto.Id != Guid.Empty
                ? new TransactionId(dto.Id)
                : new TransactionId(Guid.NewGuid());
            var fiatAmount = new FiatAmount(dto.FiatAmountInUsd, FiatCurrency.UsDollar);
            var btcAmount = new BitcoinAmount(dto.BtcAmount);
            var marketPriceInUsd = new FiatAmount(dto.MarketPriceInUsd, FiatCurrency.UsDollar);

            ITransactionSource source;

            if (dto.Source?.Type == TransactionSourceType.Wallet)
            {
                BitcoinWalletId? walletId = null;
                if (!string.IsNullOrWhiteSpace(dto.Source.Identifier)
                    && Guid.TryParse(dto.Source.Identifier, out var walletGuid))
                {
                    walletId = new BitcoinWalletId(walletGuid);
                }

                source = TransactionSource.FromWallet(walletId, dto.Source.Name);
            }
            else if (dto.Source?.Type == TransactionSourceType.CryptoExchange)
            {
                CryptoExchangeName? exchangeName = null;
                if (!string.IsNullOrWhiteSpace(dto.Source.Identifier)
                    && int.TryParse(dto.Source.Identifier, out var exchangeId)
                    && Enum.IsDefined(typeof(CryptoExchangeName), exchangeId))
                {
                    exchangeName = (CryptoExchangeName)exchangeId;
                }

                source = TransactionSource.FromExchange(exchangeName, dto.Source?.Name);
            }
            else
            {
                source = TransactionSource.Unknown;
            }

            var transaction = Transaction.Restore(
                portfolio.Id,
                id,
                dto.Type,
                fiatAmount,
                btcAmount,
                dto.Timestamp,
                marketPriceInUsd,
                source,
                note: dto.Note
            );

            restoredTransactions.Add(transaction);
        }

        // Silently skip duplicate transactions during import
        portfolio.RestoreTransactions(restoredTransactions);

        await _portfolioRepository.StoreAsync(portfolio, cancellationToken);

        return new SuccessResult();
    }
}
