using Hodler.Integration.Repositories.Portfolios.Context;
using Hodler.Integration.Repositories.Portfolios.Entities;
using Microsoft.EntityFrameworkCore;

namespace Hodler.ApiService.Tests.Portfolios;

public class BlockchainTransactionModelTests
{
    [Fact]
    public void PrimaryKey_ScopesTransactionHashToTheWallet()
    {
        var options = new DbContextOptionsBuilder<PortfolioDbContext>()
            .UseNpgsql("Host=localhost;Database=test;Username=test;Password=test")
            .Options;
        using var context = new PortfolioDbContext(options);

        var primaryKey = context
            .Model.FindEntityType(typeof(BlockchainTransaction))!
            .FindPrimaryKey()!;

        Assert.Equal(
            [nameof(BlockchainTransaction.BitcoinWalletId), nameof(BlockchainTransaction.TransactionHash)],
            primaryKey.Properties.Select(property => property.Name)
        );
    }
}
