using System.Text.Json;
using Hodler.Application.Portfolios.Backup;
using Hodler.Application.Portfolios.Commands.ImportPortfolio;
using Hodler.Application.Portfolios.Services;
using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Results;
using Hodler.Domain.Users.Models;
using Microsoft.Extensions.Logging.Abstractions;

namespace Hodler.ApiService.Tests.Portfolios;

public class ImportPortfolioCommandHandlerTests
{
    private readonly Mock<IPortfolioCommandService> _portfolioCommandService = new();
    private readonly Mock<IPortfolioBackupEncryptionService> _encryptionService = new();

    private static readonly UserId User = new(Guid.NewGuid());

    private ImportPortfolioCommandHandler CreateSut() => new(
        _portfolioCommandService.Object,
        _encryptionService.Object,
        new FakeTransactionService(),
        NullLogger<ImportPortfolioCommandHandler>.Instance
    );

    private static string BackupJson(int transactionCount) =>
        JsonSerializer.Serialize(new PortfolioBackup
        {
            Version = "1.0",
            Encrypted = false,
            Transactions = Enumerable
                .Range(0, transactionCount)
                .Select(_ => new BackupTransactionDto { Id = Guid.NewGuid() })
                .ToList(),
        });

    [Fact]
    public async Task Import_WithMoreTransactionsThanTheCap_FailsWithoutPersisting()
    {
        var content = BackupJson(ImportPortfolioCommandHandler.MaxImportTransactions + 1);

        var result = await CreateSut().Handle(
            new ImportPortfolioCommand(User, content, null),
            CancellationToken.None
        );

        var failure = Assert.IsType<FailureResult>(result);
        Assert.IsType<BackupTooLargeFailure>(Assert.Single(failure.Failures));
        _portfolioCommandService.Verify(
            x => x.ImportTransactionsAsync(
                It.IsAny<UserId>(),
                It.IsAny<IReadOnlyCollection<BackupTransactionDto>>(),
                It.IsAny<CancellationToken>()),
            Times.Never
        );
    }

    [Fact]
    public async Task Import_AtTheCap_IsPersisted()
    {
        var content = BackupJson(ImportPortfolioCommandHandler.MaxImportTransactions);
        _portfolioCommandService
            .Setup(x => x.ImportTransactionsAsync(
                User,
                It.IsAny<IReadOnlyCollection<BackupTransactionDto>>(),
                It.IsAny<CancellationToken>()))
            .ReturnsAsync(new SuccessResult());

        var result = await CreateSut().Handle(
            new ImportPortfolioCommand(User, content, null),
            CancellationToken.None
        );

        Assert.True(result.IsSuccess);
        _portfolioCommandService.Verify(
            x => x.ImportTransactionsAsync(
                User,
                It.Is<IReadOnlyCollection<BackupTransactionDto>>(
                    t => t.Count == ImportPortfolioCommandHandler.MaxImportTransactions),
                It.IsAny<CancellationToken>()),
            Times.Once
        );
    }

    [Fact]
    public async Task Import_WithMalformedJson_Fails()
    {
        var result = await CreateSut().Handle(
            new ImportPortfolioCommand(User, "{ not json", null),
            CancellationToken.None
        );

        var failure = Assert.IsType<FailureResult>(result);
        Assert.IsType<InvalidBackupFormatFailure>(Assert.Single(failure.Failures));
    }

    private sealed class FakeTransactionService : ITransactionService
    {
        public Task<ITransactionScope> BeginTransactionAsync(
            CancellationToken cancellationToken = default
        ) => Task.FromResult<ITransactionScope>(new FakeTransactionScope());

        private sealed class FakeTransactionScope : ITransactionScope
        {
            public Task CommitAsync(CancellationToken cancellationToken) => Task.CompletedTask;

            public Task RollbackAsync(CancellationToken cancellationToken) => Task.CompletedTask;

            public ValueTask DisposeAsync() => ValueTask.CompletedTask;
        }
    }
}
