using Hodler.Application.Portfolios.Services.BitcoinBlockchain;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Models;
using Microsoft.Extensions.Logging.Abstractions;

namespace Hodler.ApiService.Tests.Portfolios;

/// <summary>
/// Live proof-of-concept against Blockstream's public API. These tests are opt-in so the
/// default CI suite stays offline; run them with <c>HODLER_RUN_LIVE_TESTS=1</c>.
/// </summary>
[Trait("Category", "Integration")]
public class BitcoinBlockchainServiceIntegrationTests
{
    // BIP84 test-vector address from BIP84; it has 180 confirmed transactions, enough
    // to require several Blockstream pages.
    private const string PaginatedAddress = "bc1qcr8te4kr609gcawutmrza0j4xv80jy8z306fyu";

    // Same BIP84 account, second address. It has a short history and proves that the
    // service merges multiple addresses into one wallet.
    private const string SecondAddress = "bc1qku0qh0mc00y8tk0n65x2tqw4trlspak0fnjmfz";

    // Long-lived public address with a positive balance; used only for the balance call.
    private const string FundedAddress = "1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa";

    private static bool LiveTestsEnabled =>
        Environment.GetEnvironmentVariable("HODLER_RUN_LIVE_TESTS") == "1";

    /// <summary>
    /// Esplora endpoint used by the live tests. Point it at another deployment (for example
    /// mempool.space) when the public Blockstream API is rate-limiting the machine.
    /// </summary>
    private static string? BlockstreamUrl =>
        Environment.GetEnvironmentVariable("HODLER_LIVE_BLOCKSTREAM_URL");

    [Fact]
    public async Task GetTransactionsAsync_WithPublicAddress_ReturnsMoreThanOnePage()
    {
        if (!LiveTestsEnabled)
            return;

        var service = CreateService();
        var wallet = CreateWallet(PaginatedAddress);

        var history = await service.GetTransactionsAsync(wallet);
        var transactions = history.Transactions;

        Assert.True(history.IsComplete);
        Assert.True(
            transactions.Count >= 180,
            $"Expected the full public history (>= 180 transactions), got {transactions.Count}."
        );
        Assert.Equal(
            transactions.Count,
            transactions.Select(transaction => transaction.TransactionHash.Value).Distinct().Count()
        );
        Assert.All(
            transactions,
            transaction =>
            {
                Assert.True(
                    transaction.Timestamp >= new DateTimeOffset(2009, 1, 3, 0, 0, 0, TimeSpan.Zero),
                    $"Transaction {transaction.TransactionHash.Value} has an invalid timestamp."
                );
                Assert.True(transaction.Timestamp <= DateTimeOffset.UtcNow.AddDays(1));
            }
        );
    }

    [Fact]
    public async Task GetTransactionsAsync_WithMultiplePublicAddresses_MergesTheirHistory()
    {
        if (!LiveTestsEnabled)
            return;

        var service = CreateService();
        var wallet = CreateWallet(PaginatedAddress, SecondAddress);

        var history = await service.GetTransactionsAsync(wallet);
        var transactions = history.Transactions;

        Assert.True(history.IsComplete);
        Assert.True(transactions.Count > 25);
        Assert.Equal(
            transactions.Count,
            transactions.Select(transaction => transaction.TransactionHash.Value).Distinct().Count()
        );
    }

    [Fact]
    public async Task SyncAsync_WithPublicAddress_ImportsEveryFlowAndMatchesTheBalance()
    {
        if (!LiveTestsEnabled)
            return;

        var service = CreateService();
        var wallet = CreateWallet(PaginatedAddress);

        var syncResult = await wallet.SyncAsync(service);

        Assert.True(syncResult.IsSuccess);
        var synced = syncResult.Value;

        var netBitcoin = synced.Transactions.Sum(transaction =>
            transaction.Type == TransactionType.Received
                ? transaction.BtcAmount.Amount
                : -transaction.BtcAmount.Amount
        );

        Assert.True(synced.Transactions.Count >= 180);
        Assert.Equal(synced.Balance.Amount, netBitcoin);
    }

    [Fact]
    public async Task GetCurrentBalanceAsync_WithFundedPublicAddress_ReturnsPositiveBalance()
    {
        if (!LiveTestsEnabled)
            return;

        var service = CreateService();
        var addresses = BitcoinAddresses.From([FundedAddress]);

        var balance = await service.GetCurrentBalanceAsync(addresses);

        Assert.True(
            balance.Amount > 0,
            $"Expected the public address {FundedAddress} to have a positive balance."
        );
    }

    private static BitcoinBlockchainService CreateService() =>
        new(
            new HttpClient { Timeout = TimeSpan.FromSeconds(90) },
            NullLogger<BitcoinBlockchainService>.Instance,
            new StubHistoricalBitcoinPriceProvider(),
            pageRequestIntervalMilliseconds: 0,
            blockstreamUrl: BlockstreamUrl
        );

    private static IBitcoinWallet CreateWallet(params string[] addresses) =>
        BitcoinWallet.Create(
            new PortfolioId(Guid.NewGuid()),
            BitcoinAddresses.From(addresses),
            new WalletName("Public wallet")
        );

    private sealed class StubHistoricalBitcoinPriceProvider : IHistoricalBitcoinPriceProvider
    {
        private const decimal UsdPrice = 50_000m;

        public Task<IBitcoinPrice> GetHistoricalPriceOnDateAsync(
            FiatCurrency fiatCurrency,
            DateOnly date,
            CancellationToken cancellationToken = default
        ) => Task.FromResult<IBitcoinPrice>(new StubBitcoinPrice(date, fiatCurrency));

        public Task<Dictionary<DateOnly, IBitcoinPrice>> GetHistoricalPriceOfDateIntervalAsync(
            FiatCurrency fiatCurrency,
            DateOnly startDate,
            DateOnly endDate,
            CancellationToken cancellationToken = default
        )
        {
            var prices = new Dictionary<DateOnly, IBitcoinPrice>();
            for (var date = startDate; date <= endDate; date = date.AddDays(1))
                prices[date] = new StubBitcoinPrice(date, fiatCurrency);

            return Task.FromResult(prices);
        }

        private sealed record StubBitcoinPrice(DateOnly Date, FiatCurrency Currency) : IBitcoinPrice
        {
            public FiatAmount Price => new(UsdPrice, Currency);
            public FiatAmount? Open => null;
            public FiatAmount? High => null;
            public FiatAmount? Low => null;
            public FiatAmount Close => new(UsdPrice, Currency);
            public FiatAmount? Volume => null;

            public bool Equals(IBitcoinPrice? other) =>
                other is not null && Date == other.Date && Equals(Currency, other.Currency);

            public void OnBeforeStore()
            {
            }

            public void OnAfterStore()
            {
            }

            public DomainEventQueue DomainEventQueue { get; } = new();
        }
    }
}
