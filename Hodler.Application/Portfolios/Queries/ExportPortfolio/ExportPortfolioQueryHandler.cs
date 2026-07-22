using System.Text;
using System.Text.Json;
using Hodler.Application.Portfolios.Backup;
using Hodler.Application.Portfolios.Services;
using Hodler.Application.Shared.Queries;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Portfolios.Services;
using Hodler.Domain.Shared.Models;
using Mapster;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Portfolios.Queries.ExportPortfolio;

public class ExportPortfolioQueryHandler(
    IServiceScopeFactory serviceScopeFactory,
    ILogger<ExportPortfolioQueryHandler> logger
) : QueryHandler<ExportPortfolioQuery, ExportPortfolioResult>(logger)
{
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        WriteIndented = true
    };

    protected override async Task<ExportPortfolioResult> HandleQueryAsync(
        ExportPortfolioQuery request,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(request);

        using var scope = serviceScopeFactory.CreateScope();
        var portfolioQueryService = scope.ServiceProvider.GetRequiredService<IPortfolioQueryService>();
        var encryptionService = scope.ServiceProvider.GetRequiredService<IPortfolioBackupEncryptionService>();

        var portfolio = await portfolioQueryService.FindOrCreatePortfolioAsync(request.UserId, cancellationToken);

        var transactions = portfolio.ManualTransactions.NonRemovedTransactions.ToList();

        if (request.Format == ExportFormat.Csv)
        {
            var csv = BuildCsv(transactions);
            var content = Encoding.UTF8.GetBytes(csv);
            var exportedAt = DateTimeOffset.UtcNow;
            var fileName = $"portfolio-export-{exportedAt:yyyyMMdd-HHmmss}.csv";
            return new ExportPortfolioResult(
                new PortfolioBackupFile(content, fileName, "text/csv"));
        }

        var backupTxs = transactions.Select(t => t.Adapt<BackupTransactionDto>()).ToList();
        var exportedAt2 = DateTimeOffset.UtcNow;
        PortfolioBackup backup;

        if (!string.IsNullOrWhiteSpace(request.EncryptionKey))
        {
            var transactionsJson = JsonSerializer.Serialize(backupTxs, JsonOptions);
            var encryptedData = encryptionService.Encrypt(transactionsJson, request.EncryptionKey);

            backup = new PortfolioBackup
            {
                Version = PortfolioBackupConstants.Version,
                Encrypted = true,
                ExportedAt = exportedAt2,
                EncryptedData = encryptedData
            };
        }
        else
        {
            backup = new PortfolioBackup
            {
                Version = PortfolioBackupConstants.Version,
                Encrypted = false,
                ExportedAt = exportedAt2,
                Transactions = backupTxs
            };
        }

        var json = JsonSerializer.Serialize(backup, JsonOptions);
        var fileContent = Encoding.UTF8.GetBytes(json);

        var file = new PortfolioBackupFile(
            fileContent,
            PortfolioBackupConstants.FileName,
            PortfolioBackupConstants.MediaType
        );

        return new ExportPortfolioResult(file);
    }

    private static string BuildCsv(List<Transaction> transactions)
    {
        var sb = new StringBuilder();
        sb.AppendLine("date,instrumentType,quantity,activityType,unitPrice,currency,fee,amount,note");

        foreach (var tx in transactions.OrderBy(t => t.Timestamp))
        {
            var date = tx.Timestamp.ToString("yyyy-MM-dd");
            var instrument = "BTC";
            var quantity = tx.BtcAmount.Amount.ToString("F8");
            var activityType = MapActivityType(tx.Type);
            var unitPrice = tx.MarketPriceInUsd.Amount.ToString("F2");
            var currency = "USD";
            var fee = tx.TransactionFee?.Amount.ToString("F8") ?? "";
            var amount = tx.FiatAmountInUsd.Amount.ToString("F2");
            var note = EscapeCsv(tx.Note);

            sb.AppendLine(
                $"{date},{instrument},{quantity},{activityType},{unitPrice},{currency},{fee},{amount},{note}");
        }

        return sb.ToString();
    }

    private static string MapActivityType(TransactionType type) => type switch
    {
        TransactionType.Buy => "BUY",
        TransactionType.Sell => "SELL",
        TransactionType.Sent => "WITHDRAWAL",
        TransactionType.Received => "DEPOSIT",
        _ => "UNKNOWN"
    };

    private static string EscapeCsv(string? value)
    {
        if (string.IsNullOrEmpty(value)) return "";
        if (value.Contains(',') || value.Contains('"') || value.Contains('\n'))
            return $"\"{value.Replace("\"", "\"\"")}\"";
        return value;
    }
}
