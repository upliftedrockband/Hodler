using System.Security.Cryptography;
using System.Text.Json;
using Hodler.Application.Portfolios.Backup;
using Hodler.Application.Portfolios.Services;
using Hodler.Application.Shared.Commands;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Commands.ImportPortfolio;

public class ImportPortfolioCommandHandler(
    IPortfolioCommandService portfolioCommandService,
    IPortfolioBackupEncryptionService encryptionService,
    ITransactionService transactionService,
    ILogger<ImportPortfolioCommandHandler> logger
) : CommandHandler<ImportPortfolioCommand, IResult>(transactionService, logger)
{
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true
    };

    /// <summary>
    /// A backup only contains manual transactions, so anything above this is either
    /// corrupt or abusive; parse and persist nothing beyond the cap.
    /// </summary>
    public const int MaxImportTransactions = 10_000;

    protected override async Task<IResult> HandleCommandAsync(
        ImportPortfolioCommand request,
        CancellationToken cancellationToken
    )
    {
        PortfolioBackup? backup;

        try
        {
            backup = JsonSerializer.Deserialize<PortfolioBackup>(request.BackupContent, JsonOptions);
        }
        catch (JsonException)
        {
            return new FailureResult(new InvalidBackupFormatFailure());
        }

        if (backup is null)
            return new FailureResult(new InvalidBackupFormatFailure());

        if (backup.Version != PortfolioBackupConstants.Version)
            return new FailureResult(new InvalidBackupFormatFailure());

        List<BackupTransactionDto>? transactions;

        if (backup.Encrypted)
        {
            if (string.IsNullOrWhiteSpace(request.EncryptionKey))
                return new FailureResult(new InvalidEncryptionKeyFailure());

            if (string.IsNullOrWhiteSpace(backup.EncryptedData))
                return new FailureResult(new InvalidBackupFormatFailure());

            try
            {
                var decryptedJson = encryptionService.Decrypt(backup.EncryptedData, request.EncryptionKey);
                transactions = JsonSerializer.Deserialize<List<BackupTransactionDto>>(decryptedJson, JsonOptions);
            }
            catch (Exception ex) when (ex is CryptographicException or FormatException or JsonException)
            {
                return new FailureResult(new InvalidEncryptionKeyFailure());
            }
        }
        else
        {
            transactions = backup.Transactions;
        }

        if (transactions is null)
            return new FailureResult(new InvalidBackupFormatFailure());

        if (transactions.Count > MaxImportTransactions)
            return new FailureResult(new BackupTooLargeFailure(MaxImportTransactions));

        return await portfolioCommandService.ImportTransactionsAsync(request.UserId, transactions, cancellationToken);
    }
}
