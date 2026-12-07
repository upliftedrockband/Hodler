using Hodler.ApiService.Mappings.Portfolios;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;
using Mapster;

namespace Hodler.ApiService.Tests.Portfolios;

public class PortfolioInfoMappingTests
{
    static PortfolioInfoMappingTests()
    {
        TypeAdapterConfig.GlobalSettings.Apply(new PortfolioInfoMapping());
    }

    private static PortfolioInfo PortfolioWith(int transactionCount) =>
        new(
            new PortfolioId(Guid.NewGuid()),
            Enumerable
                .Range(0, transactionCount)
                .Select(i => new TransactionInfo(
                    new TransactionId(Guid.NewGuid()),
                    TransactionType.Buy,
                    new FiatAmount(100, FiatCurrency.UsDollar),
                    new BitcoinAmount(0.001m),
                    new FiatAmount(50_000, FiatCurrency.UsDollar),
                    DateTimeOffset.UnixEpoch.AddMinutes(i),
                    TransactionSource.Unknown
                ))
                .ToList()
        );

    [Fact]
    public void Map_AtTheLimit_KeepsEveryTransaction()
    {
        var dto = PortfolioInfoMapping.MapPortfolioTransactions(
            PortfolioWith(PortfolioInfoMapping.MaxTransactionsInResponse)
        );

        Assert.Equal(PortfolioInfoMapping.MaxTransactionsInResponse, dto.Transactions.Count);
        Assert.Equal(PortfolioInfoMapping.MaxTransactionsInResponse, dto.TotalTransactions);
        Assert.False(dto.Truncated);
    }

    [Fact]
    public void Map_AboveTheLimit_IsCappedAndReportsTheRealTotal()
    {
        var total = PortfolioInfoMapping.MaxTransactionsInResponse + 25;

        var dto = PortfolioInfoMapping.MapPortfolioTransactions(PortfolioWith(total));

        Assert.Equal(PortfolioInfoMapping.MaxTransactionsInResponse, dto.Transactions.Count);
        Assert.Equal(total, dto.TotalTransactions);
        Assert.True(dto.Truncated);
    }
}
