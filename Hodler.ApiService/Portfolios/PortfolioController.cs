using Hodler.Application.BitcoinPrices.Queries.BitcoinPriceAtDate;
using Hodler.Application.BitcoinPrices.Queries.BitcoinPriceHistory;
using Hodler.Application.Portfolios.Commands.AddTransaction;
using Hodler.Application.Portfolios.Commands.ChangeDisplayCurrency;
using Hodler.Application.Portfolios.Commands.ChangeTaxExemptionPeriod;
using Hodler.Application.Portfolios.Commands.DisconnectExchange;
using Hodler.Application.Portfolios.Commands.ImportPortfolio;
using Hodler.Application.Portfolios.Commands.ModifyTransaction;
using Hodler.Application.Portfolios.Commands.RemoveTransaction;
using Hodler.Application.Portfolios.Commands.SyncWithExchange;
using Hodler.Application.Portfolios.Commands.UpdateTransactionNote;
using Hodler.Application.Portfolios.Queries.ConnectedExchanges;
using Hodler.Application.Portfolios.Queries.ExportPortfolio;
using Hodler.Application.Portfolios.Queries.PortfolioInfo;
using Hodler.Application.Portfolios.Queries.PortfolioSummary;
using Hodler.Application.Portfolios.Queries.PortfolioValueChart;
using Hodler.Contracts.Portfolios.AddTransaction;
using Hodler.Contracts.Portfolios.BitcoinPriceHistory;
using Hodler.Contracts.Portfolios.ChangeDisplayCurrency;
using Hodler.Contracts.Portfolios.ChangeTaxExemptionPeriod;
using Hodler.Contracts.Portfolios.ConnectedExchanges;
using Hodler.Contracts.Portfolios.Export;
using Hodler.Contracts.Portfolios.ModifyTransaction;
using Hodler.Contracts.Portfolios.PortfolioSummary;
using Hodler.Contracts.Portfolios.PortfolioValueChart;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Shared.Results;
using Mapster;
using MediatR;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.ModelBinding;
using Microsoft.AspNetCore.RateLimiting;
using ContractFiatCurrency = Hodler.Contracts.Shared.FiatCurrency;
using FiatAmountDto = Hodler.Contracts.Shared.FiatAmountDto;

namespace Hodler.ApiService.Portfolios;

/// <summary>
/// Handles portfolio-related operations such as retrieving summaries, charts, and transactions,
/// as well as managing transactions and synchronizing data with external exchanges.
/// </summary>
public class PortfolioController(IMediator mediator) : ApiController
{
    /// <summary>
    /// Retrieves a summarized view of the user's portfolio, including details such as net investment,
    /// total Bitcoin holdings, current Bitcoin price, portfolio value, return on investment, and
    /// other related metrics.
    /// </summary>
    /// <param name="cancellationToken">
    /// A token to monitor for cancellation requests, used to terminate the asynchronous operation early if necessary.
    /// </param>
    /// <returns>
    /// An <see cref="IActionResult"/> containing the portfolio summary data encapsulated in a <see cref="PortfolioSummaryDto"/> object.
    /// </returns>
    [HttpGet("summary")]
    [ProducesResponseType(typeof(PortfolioSummaryDto), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetPortfolioSummaryAsync(CancellationToken cancellationToken)
    {
        var result = await mediator.Send(new PortfolioSummaryQuery(UserId), cancellationToken);
        var dto = result.Adapt<PortfolioSummaryDto>();

        return Ok(dto);
    }

    /// <summary>
    /// Retrieves the portfolio value chart data for the authenticated user,
    /// providing details such as chart points representing portfolio value over time,
    /// total portfolio value in fiat currency, and return on investment percentage.
    /// </summary>
    /// <param name="cancellationToken">
    /// A token to monitor for cancellation requests, used to terminate the asynchronous operation early if necessary.
    /// </param>
    /// <returns>
    /// An <see cref="IActionResult"/> containing the portfolio value chart data encapsulated in a <see cref="PortfolioValueChartDto"/> object.
    /// </returns>
    [HttpGet("valueChart")]
    [ProducesResponseType(typeof(PortfolioValueChartDto), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetPortfolioValueChartAsync(CancellationToken cancellationToken)
    {
        var request = new PortfolioValueChartQuery(UserId);
        var response = await mediator.Send(request, cancellationToken);
        var dto = response.Adapt<PortfolioValueChartDto>();

        return Ok(dto);
    }

    /// <summary>
    /// Retrieves the bitcoin market price on a specific day in the requested fiat currency. The
    /// client uses it to prefill the fiat amount when the transaction date changes.
    /// </summary>
    /// <param name="date">The day to look up, in ISO format (for example <c>2024-01-31</c>).</param>
    /// <param name="currency">The fiat currency the price should be expressed in.</param>
    /// <param name="cancellationToken">A token to monitor for cancellation requests.</param>
    /// <returns>
    /// The market price of one bitcoin as a <see cref="FiatAmountDto"/>, or 404 when no price is
    /// stored for that day.
    /// </returns>
    [HttpGet("bitcoinPrice")]
    [ProducesResponseType(typeof(FiatAmountDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IActionResult> GetBitcoinPriceAsync(
        [FromQuery] DateOnly date,
        [FromQuery] ContractFiatCurrency currency,
        CancellationToken cancellationToken
    )
    {
        if (!Enum.IsDefined(currency))
            return BadRequest("Unsupported fiat currency.");

        var query = new BitcoinPriceAtDateQuery(
            Domain.Shared.Models.FiatCurrency.GetById((int)currency),
            date
        );

        var price = await mediator.Send(query, cancellationToken);

        return price is null ? NotFound() : Ok(price.Adapt<FiatAmountDto>());
    }

    /// <summary>
    /// Retrieves the stored daily closing prices of one bitcoin between two days, oldest first. The
    /// insights page reads a whole window at once to show which sessions moved the price, instead of
    /// issuing one request per day. Days the instance has no close for are simply absent from the
    /// result, so the client can never mistake a gap for a zero.
    /// </summary>
    /// <param name="from">First day of the window, in ISO format (for example <c>2024-01-01</c>).</param>
    /// <param name="to">Last day of the window, in ISO format (for example <c>2024-01-31</c>).</param>
    /// <param name="currency">The fiat currency the prices should be expressed in.</param>
    /// <param name="cancellationToken">A token to monitor for cancellation requests.</param>
    /// <returns>The closes that exist in the window, as <see cref="BitcoinPriceHistoryPointDto"/> items.</returns>
    [HttpGet("bitcoinPriceHistory")]
    [ProducesResponseType(
        typeof(IReadOnlyCollection<BitcoinPriceHistoryPointDto>),
        StatusCodes.Status200OK
    )]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> GetBitcoinPriceHistoryAsync(
        [FromQuery] DateOnly from,
        [FromQuery] DateOnly to,
        [FromQuery] ContractFiatCurrency currency,
        CancellationToken cancellationToken
    )
    {
        if (!Enum.IsDefined(currency))
            return BadRequest("Unsupported fiat currency.");

        if (to < from)
            return BadRequest("The end date must not be before the start date.");

        if (to.DayNumber - from.DayNumber >= BitcoinPriceHistoryQuery.MaxDays)
            return BadRequest(
                $"A price history window can span at most {BitcoinPriceHistoryQuery.MaxDays} days."
            );

        var query = new BitcoinPriceHistoryQuery(
            Domain.Shared.Models.FiatCurrency.GetById((int)currency),
            from,
            to
        );

        var prices = await mediator.Send(query, cancellationToken);
        var points = prices
            .Select(price => new BitcoinPriceHistoryPointDto
            {
                Date = price.Date,
                Price = price.Price.Adapt<FiatAmountDto>(),
            })
            .ToList();

        return Ok(points);
    }

    /// <summary>
    /// Retrieves a list of transactions associated with the user's portfolio, including transaction-specific
    /// details such as type, amount, market price, and timestamp.
    /// </summary>
    /// <param name="cancellationToken">
    /// A token to monitor for cancellation requests, used to terminate the asynchronous operation early if necessary.
    /// </param>
    /// <returns>
    /// An <see cref="IActionResult"/> containing the portfolio transactions data encapsulated in a <see cref="PortfolioTransactionsDto"/> object.
    /// </returns>
    [HttpGet("transactions")]
    [ProducesResponseType(typeof(PortfolioTransactionsDto), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetPortfolioTransactionsAsync(CancellationToken cancellationToken)
    {
        var request = new PortfolioInfoQuery(UserId);
        var response = await mediator.Send(request, cancellationToken);
        var dto = response.Adapt<PortfolioTransactionsDto>();

        return Ok(dto);
    }

    /// <summary>
    /// Adds a new transaction to the user's portfolio, including details such as date, Bitcoin amount, fiat amount,
    /// transaction type, and optionally the crypto exchange through which the transaction was executed.
    /// </summary>
    /// <param name="request">
    /// The request containing the transaction details, including date, Bitcoin amount, fiat amount, transaction type,
    /// and the optional crypto exchange name.
    /// </param>
    /// <param name="cancellationToken">
    /// A token to monitor for cancellation requests, used to terminate the asynchronous operation early if necessary.
    /// </param>
    /// <returns>
    /// An <see cref="IActionResult"/> indicating the outcome of the operation. A successful addition returns a StatusCodes.Status200OK OK
    /// response, while failures return a 400 Bad Request response.
    /// </returns>
    [HttpPost("transactions")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> AddTransactionAsync(
        [FromBody] AddTransactionRequestContract request,
        CancellationToken cancellationToken
    )
    {
        var sourceError = ValidateTransactionSource(request.TransactionSource);
        if (sourceError is not null)
            return BadRequest(sourceError);

        var command = new AddTransactionCommand(
            UserId,
            request.Timestamp,
            request.BitcoinAmount,
            request.FiatAmount.Adapt<FiatAmount>(),
            request.Type,
            request.TransactionSource?.Adapt<ITransactionSource>(),
            note: request.Note
        );

        var result = await mediator.Send(command, cancellationToken);

        return result.IsSuccess ? Ok(result) : BadRequest(result.Failures);
    }


    /// <summary>
    /// Modify a new transaction to the user's portfolio, including details such as date, Bitcoin amount, fiat amount,
    /// transaction type, and optionally the crypto exchange through which the transaction was executed.
    /// </summary>
    /// <param name="transactionId">the unique identifier of the transaction</param>
    /// <param name="modifyTransactionRequestContract">
    /// The request containing the transaction details, including date, Bitcoin amount, fiat amount, transaction type,
    /// and the optional crypto exchange name.
    /// </param>
    /// <param name="cancellationToken">
    /// A token to monitor for cancellation requests, used to terminate the asynchronous operation early if necessary.
    /// </param>
    /// <returns>
    /// An <see cref="IActionResult"/> indicating the outcome of the operation. A successful addition returns a StatusCodes.Status200OK OK
    /// response, while failures return a 400 Bad Request response.
    /// </returns>
    [HttpPost("transactions/{transactionId}")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> ModifyTransactionAsync(
        [FromRoute] Guid transactionId,
        [FromBody] ModifyTransactionRequestContract modifyTransactionRequestContract,
        CancellationToken cancellationToken
    )
    {
        var sourceError = ValidateTransactionSource(
            modifyTransactionRequestContract.TransactionSource
        );
        if (sourceError is not null)
            return BadRequest(sourceError);

        var request = new ModifyTransactionCommand(
            new TransactionId(transactionId),
            UserId,
            modifyTransactionRequestContract.Timestamp,
            modifyTransactionRequestContract.BitcoinAmount,
            modifyTransactionRequestContract.FiatAmount.Adapt<FiatAmount>(),
            modifyTransactionRequestContract.Type,
            modifyTransactionRequestContract.TransactionSource.Adapt<ITransactionSource>(),
            note: modifyTransactionRequestContract.Note
        );

        var result = await mediator.Send(request, cancellationToken);

        return result.IsSuccess ? Ok(result) : BadRequest(result.Failures);
    }


    /// <summary>
    /// Updates only the note of a transaction. Works for both manual transactions and on-chain
    /// wallet transactions, whose financial data is imported and must not be edited by hand.
    /// </summary>
    /// <param name="transactionId">The unique identifier of the transaction.</param>
    /// <param name="request">The request containing the new note; null or empty clears it.</param>
    /// <param name="cancellationToken">Token to monitor for cancellation requests.</param>
    /// <returns>OK when the note was stored, or Bad Request when the transaction does not exist.</returns>
    [HttpPost("transactions/{transactionId}/note")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> UpdateTransactionNoteAsync(
        [FromRoute] Guid transactionId,
        [FromBody] UpdateTransactionNoteRequestContract request,
        CancellationToken cancellationToken
    )
    {
        var command = new UpdateTransactionNoteCommand(
            new TransactionId(transactionId),
            UserId,
            string.IsNullOrWhiteSpace(request.Note) ? null : request.Note
        );

        var result = await mediator.Send(command, cancellationToken);

        return result.IsSuccess ? Ok(result) : BadRequest(result.Failures);
    }


    /// <summary>
    /// Removes a transaction from the user's portfolio based on the specified transaction ID.
    /// </summary>
    /// <param name="transactionId">
    /// The unique identifier of the transaction to be removed from the portfolio.
    /// </param>
    /// <param name="cancellationToken">
    /// A token to monitor for cancellation requests, used to terminate the asynchronous operation early if necessary.
    /// </param>
    /// <returns>
    /// An <see cref="IActionResult"/> indicating the result of the operation. Returns No Content (204) on success
    /// or Bad Request (400) if the operation fails.
    /// </returns>
    [HttpDelete("transactions/{transactionId}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> RemoveTransactionAsync(
        [FromRoute] Guid transactionId,
        CancellationToken cancellationToken
    )
    {
        var request = new RemoveTransactionCommand(UserId, new TransactionId(transactionId));
        var result = await mediator.Send(request, cancellationToken);

        return result.IsSuccess ? NoContent() : BadRequest(result.Failures);
    }


    /// <summary>
    /// Retrieves a list of connected exchanges for the authenticated user's portfolio.
    /// </summary>
    /// <param name="cancellationToken">
    /// A token to monitor for cancellation requests, used to terminate the asynchronous operation early if necessary.
    /// </param>
    /// <returns>
    /// An <see cref="IActionResult"/> containing a list of connected exchanges encapsulated in <see cref="ExchangeDto"/> objects.
    /// </returns>
    [HttpGet("connectedExchanges")]
    [ProducesResponseType(typeof(List<ExchangeDto>), StatusCodes.Status200OK)]
    public async Task<IActionResult> GetConnectedExchangesAsync(CancellationToken cancellationToken)
    {
        var request = new ConnectedExchangesQuery(UserId);
        var response = await mediator.Send(request, cancellationToken);
        var dtos = response
            .Select(x => x.Exchange.Adapt<ExchangeDto>() with { MaskedApiKey = x.MaskedApiKey })
            .ToList();

        return Ok(dtos);
    }

    [HttpPost("sync/{exchangeName}")]
    [EnableRateLimiting(ServiceConstants.RateLimitExchangeSync)]
    [ProducesResponseType(typeof(PortfolioTransactionsDto), StatusCodes.Status200OK)]
    public async Task<IActionResult> SyncWithExchangeAsync(
        CryptoExchangeName exchangeName,
        CancellationToken cancellationToken
    )
    {
        if (!CryptoExchanges.TryGet(exchangeName, out var exchange) || !exchange.IsSupported)
            return BadRequest($"Unsupported exchange '{exchangeName}'.");

        var request = new SyncWithExchangeCommand(UserId, exchangeName);
        var result = await mediator.Send(request, cancellationToken);
        var dto = result.Adapt<PortfolioTransactionsDto>();

        return Ok(dto);
    }

    /// <summary>
    /// Disconnects a crypto exchange from the user's portfolio.
    /// </summary>
    /// <param name="exchangeName">
    /// The name of the crypto exchange to disconnect from the portfolio.
    /// </param>
    /// <param name="removeTransactions">
    /// Optional flag to remove all transactions associated with this exchange.
    /// </param>
    /// <param name="cancellationToken">
    /// A token to monitor for cancellation requests, used to terminate the asynchronous operation early if necessary.
    /// </param>
    /// <returns>
    /// An <see cref="IActionResult"/> indicating the result of the operation. Returns No Content (204) on success
    /// or Bad Request (400) if the operation fails.
    /// </returns>
    [HttpDelete("exchange/{exchangeName}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> DisconnectExchangeAsync(
        [FromRoute] CryptoExchangeName exchangeName,
        [FromQuery] bool removeTransactions = false,
        CancellationToken cancellationToken = default
    )
    {
        var command = new DisconnectExchangeCommand(UserId, exchangeName, removeTransactions);
        var result = await mediator.Send(command, cancellationToken);

        return result.IsSuccess ? NoContent() : BadRequest(result.Failures);
    }

    /// <summary>
    /// Changes the display currency for the user's portfolio.
    /// </summary>
    /// <param name="contract">
    /// The request containing the new display currency to be set.
    /// </param>
    /// <param name="cancellationToken">
    /// A token to monitor for cancellation requests, used to terminate the asynchronous operation early if necessary.
    /// </param>
    /// <returns>
    /// An <see cref="IActionResult"/> indicating the result of the operation. Returns OK (200) with a boolean value
    /// indicating whether the currency was changed.
    /// </returns>
    [HttpPost("changeDisplayCurrency")]
    [ProducesResponseType(typeof(bool), StatusCodes.Status200OK)]
    public async Task<IActionResult> ChangeDisplayCurrencyAsync(
        [FromBody] ChangeDisplayCurrencyRequestContract contract,
        CancellationToken cancellationToken
    )
    {
        var command = new ChangeDisplayCurrencyCommand(
            UserId,
            FiatCurrency.GetById((int)contract.NewDisplayCurrency)
        );

        var result = await mediator.Send(command, cancellationToken);

        return result.IsSuccess
            ? Ok(result.Value)
            : BadRequest(result.Failures);
    }

    /// <summary>
    /// Changes the minimum holding period (in years) after which a Bitcoin sale is considered tax-exempt.
    /// A value of 0 means there is no minimum holding period, so every gain is always tax-exempt.
    /// </summary>
    /// <param name="contract">The request containing the new minimum holding period in years (0 to 10).</param>
    /// <param name="cancellationToken">Token to monitor for cancellation requests.</param>
    /// <returns>A successful result when the period was changed, or a bad request when the value is out of range.</returns>
    [HttpPost("changeTaxExemptionPeriod")]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> ChangeTaxExemptionPeriodAsync(
        [FromBody] ChangeTaxExemptionPeriodRequestContract contract,
        CancellationToken cancellationToken
    )
    {
        var command = new ChangeTaxExemptionPeriodCommand(
            UserId,
            contract.NewTaxExemptionMinimumHoldingPeriod
        );

        var result = await mediator.Send(command, cancellationToken);

        return result.IsSuccess ? Ok(result) : BadRequest(result.Failures);
    }

    /// <summary>
    /// Exports the user's portfolio data as a JSON backup file, optionally encrypted with a user-provided password.
    /// </summary>
    /// <param name="request">
    /// Optional request body containing an <c>encryptionKey</c> to encrypt the backup. If omitted, the backup is exported as plain JSON.
    /// </param>
    /// <param name="cancellationToken">
    /// A token to monitor for cancellation requests.
    /// </param>
    /// <returns>
    /// A downloadable <c>portfolio-backup.json</c> file containing the portfolio transactions.
    /// </returns>
    [HttpPost("export")]
    [EnableRateLimiting(ServiceConstants.RateLimitPortfolioExport)]
    [ProducesResponseType(typeof(FileContentResult), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    public async Task<IActionResult> ExportPortfolioAsync(
        [FromBody(EmptyBodyBehavior = EmptyBodyBehavior.Allow)] ExportPortfolioRequestContract? request,
        CancellationToken cancellationToken
    )
    {
        if (string.IsNullOrWhiteSpace(request?.EncryptionKey)
            && request?.AcknowledgePlaintext != true)
        {
            return BadRequest(
                "An encryption key is required. Set acknowledgePlaintext to true to export an unencrypted backup."
            );
        }

        var format = string.Equals(request?.Format, "csv", StringComparison.OrdinalIgnoreCase)
            ? ExportFormat.Csv
            : ExportFormat.Json;
        var query = new ExportPortfolioQuery(UserId, request?.EncryptionKey, format);
        var result = await mediator.Send(query, cancellationToken);

        return File(result.File.Content, result.File.MediaType, result.File.Name);
    }

    /// <summary>
    /// Imports portfolio data from a previously exported JSON backup file, optionally decrypting with a user-provided password.
    /// Duplicate transactions are silently skipped.
    /// </summary>
    /// <param name="portfolioBackup">
    /// The portfolio backup JSON file to import.
    /// </param>
    /// <param name="encryptionKey">
    /// The encryption key to decrypt the backup if it was exported with encryption.
    /// </param>
    /// <param name="cancellationToken">
    /// A token to monitor for cancellation requests.
    /// </param>
    /// <returns>
    /// An <see cref="IActionResult"/> indicating success (200 OK) or failure (400 Bad Request).
    /// </returns>
    [HttpPost("import")]
    [EnableRateLimiting(ServiceConstants.RateLimitPortfolioImport)]
    [RequestSizeLimit(5 * 1024 * 1024)]
    [RequestFormLimits(MultipartBodyLengthLimit = 5 * 1024 * 1024)]
    [ProducesResponseType(StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status413PayloadTooLarge)]
    public async Task<IActionResult> ImportPortfolioAsync(
        IFormFile portfolioBackup,
        [FromForm] string? encryptionKey,
        CancellationToken cancellationToken
    )
    {
        if (portfolioBackup == null || portfolioBackup.Length == 0)
            return BadRequest("Backup file is required and cannot be empty.");

        using var reader = new StreamReader(portfolioBackup.OpenReadStream());
        var backupContent = await reader.ReadToEndAsync(cancellationToken);

        var command = new ImportPortfolioCommand(UserId, backupContent, encryptionKey);
        var result = await mediator.Send(command, cancellationToken);

        return result.IsSuccess ? Ok() : BadRequest(result.Failures);
    }

    private const int MaxTransactionSourceNameLength = 200;

    /// <summary>
    /// Rejects malformed client-supplied transaction sources. A wallet may be named
    /// without an id (a manual label for an orphaned import), but an id that is
    /// present has to be a real GUID, and an exchange id has to name a supported
    /// exchange. Without this, arbitrary identifiers were stored and parsed later.
    /// </summary>
    private static string? ValidateTransactionSource(TransactionSourceDto? source)
    {
        if (source is null)
            return null;

        if (!Enum.IsDefined(source.Type))
            return "Unknown transaction source type.";

        if (source.Name is { Length: > MaxTransactionSourceNameLength })
            return $"The transaction source name can be at most {MaxTransactionSourceNameLength} characters.";

        switch (source.Type)
        {
            case TransactionSourceType.Unknown:
                return null;

            case TransactionSourceType.Wallet:
                return string.IsNullOrWhiteSpace(source.Identifier)
                    || Guid.TryParse(source.Identifier, out var walletId) && walletId != Guid.Empty
                        ? null
                        : "The wallet identifier is not a valid id.";

            case TransactionSourceType.CryptoExchange:
                return string.IsNullOrWhiteSpace(source.Identifier)
                    || int.TryParse(source.Identifier, out var exchangeId)
                    && Enum.IsDefined(typeof(CryptoExchangeName), exchangeId)
                        ? null
                        : "The exchange identifier is not a supported exchange.";

            default:
                return "Unknown transaction source type.";
        }
    }
}
