using System.Text;
using System.Text.Json;
using Hodler.Application.Portfolios.Backup;
using Hodler.Application.Portfolios.Services;
using Hodler.Application.Shared.Queries;
using Hodler.Domain.Portfolios.Services;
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

        var transactions = portfolio.ManualTransactions.NonRemovedTransactions
            .Select(t => t.Adapt<BackupTransactionDto>())
            .ToList();

        var exportedAt = DateTimeOffset.UtcNow;
        PortfolioBackup backup;

        if (!string.IsNullOrWhiteSpace(request.EncryptionKey))
        {
            var transactionsJson = JsonSerializer.Serialize(transactions, JsonOptions);
            var encryptedData = encryptionService.Encrypt(transactionsJson, request.EncryptionKey);

            backup = new PortfolioBackup
            {
                Version = PortfolioBackupConstants.Version,
                Encrypted = true,
                ExportedAt = exportedAt,
                EncryptedData = encryptedData
            };
        }
        else
        {
            backup = new PortfolioBackup
            {
                Version = PortfolioBackupConstants.Version,
                Encrypted = false,
                ExportedAt = exportedAt,
                Transactions = transactions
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
}
