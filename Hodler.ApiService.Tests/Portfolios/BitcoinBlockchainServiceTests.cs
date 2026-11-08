using System.Net;
using System.Text;
using System.Text.Json;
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
/// Unit coverage for Blockstream pagination, multi-address aggregation and timestamp handling.
/// The live API is covered separately in <see cref="BitcoinBlockchainServiceIntegrationTests"/>.
/// </summary>
public class BitcoinBlockchainServiceTests
{
    private const string AddressA = "1BoatSLRHtKNngkdXEeobR76b53LETtpyT";
    private const string AddressB = "1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa";
    private const string ExternalAddress = "3J98t1WpEZ73CNmQviecrnyiWrnqRhWNLy";
    private const long BlockTime = 1_700_000_000;

    [Fact]
    public async Task GetTransactionsAsync_FollowsPaginationUntilTheLastPage()
    {
        var handler = new StubHttpMessageHandler();
        var firstPage = Enumerable.Range(0, 25).Select(index => CreateTransactionJson($"tx-{index}")).ToList();
        var secondPage = Enumerable.Range(25, 25).Select(index => CreateTransactionJson($"tx-{index}")).ToList();
        var lastPage = Enumerable.Range(50, 3).Select(index => CreateTransactionJson($"tx-{index}")).ToList();

        handler.AddMempool(AddressA, []);
        handler.AddChainPage(AddressA, null, firstPage);
        handler.AddChainPage(AddressA, "tx-24", secondPage);
        handler.AddChainPage(AddressA, "tx-49", lastPage);

        var service = CreateService(handler);
        var wallet = CreateWallet(AddressA);

        var transactions = await service.GetTransactionsAsync(wallet);

        Assert.Equal(53, transactions.Count);
        Assert.Equal(53, transactions.Select(transaction => transaction.TransactionHash.Value).Distinct().Count());
        Assert.Contains(handler.Requests, request => request.EndsWith("/txs/chain"));
        Assert.Contains(handler.Requests, request => request.EndsWith("/txs/chain/tx-24"));
        Assert.Contains(handler.Requests, request => request.EndsWith("/txs/chain/tx-49"));
    }

    [Fact]
    public async Task GetTransactionsAsync_DeduplicatesTransactionsSharedByMultipleAddresses()
    {
        var handler = new StubHttpMessageHandler();
        var shared = CreateTransactionJson(
            "shared-tx",
            outputs:
            [
                (AddressA, 6_000),
                (AddressB, 3_000),
            ]
        );

        handler.AddMempool(AddressA, [shared]);
        handler.AddChainPage(AddressA, null, []);
        handler.AddMempool(AddressB, [shared]);
        handler.AddChainPage(AddressB, null, []);

        var service = CreateService(handler);
        var wallet = CreateWallet(AddressA, AddressB);

        var transactions = await service.GetTransactionsAsync(wallet);

        var transaction = Assert.Single(transactions);
        Assert.Equal("shared-tx", transaction.TransactionHash.Value);
        Assert.Equal(BitcoinAmount.FromSatoshis(9_000), transaction.BtcAmount);
        Assert.Equal(TransactionType.Received, transaction.Type);
    }

    [Fact]
    public async Task GetTransactionsAsync_UnconfirmedTransaction_UsesCurrentTimeInsteadOf1970()
    {
        var handler = new StubHttpMessageHandler();
        handler.AddMempool(
            AddressA,
            [CreateTransactionJson("pending-tx", confirmed: false, blockTime: 0)]
        );
        handler.AddChainPage(AddressA, null, []);

        var service = CreateService(handler);
        var wallet = CreateWallet(AddressA);

        var before = DateTimeOffset.UtcNow.AddSeconds(-1);
        var transactions = await service.GetTransactionsAsync(wallet);
        var after = DateTimeOffset.UtcNow.AddSeconds(1);

        var transaction = Assert.Single(transactions);
        Assert.Equal(BlockchainTransactionStatus.Pending, transaction.Status);
        Assert.InRange(transaction.Timestamp, before, after);
    }

    [Fact]
    public async Task GetTransactionsAsync_CalculatesNetAmountAcrossAllWalletAddresses()
    {
        var handler = new StubHttpMessageHandler();
        var transaction = CreateTransactionJson(
            "spend-tx",
            inputAddress: AddressA,
            inputValue: 10_000,
            outputs:
            [
                (AddressA, 6_000),
                (AddressB, 3_000),
                (ExternalAddress, 1_000),
            ]
        );

        handler.AddMempool(AddressA, []);
        handler.AddChainPage(AddressA, null, [transaction]);
        handler.AddMempool(AddressB, []);
        handler.AddChainPage(AddressB, null, []);

        var service = CreateService(handler);
        var wallet = CreateWallet(AddressA, AddressB);

        var mapped = Assert.Single(await service.GetTransactionsAsync(wallet));

        Assert.Equal(BitcoinAmount.FromSatoshis(1_000), mapped.BtcAmount);
        Assert.Equal(TransactionType.Sent, mapped.Type);
        Assert.Equal(AddressA, mapped.FromAddress.Value);
        Assert.Equal(ExternalAddress, mapped.ToAddress.Value);
    }

    [Fact]
    public async Task GetTransactionsAsync_ReturnsTransactionsNewestFirst()
    {
        var handler = new StubHttpMessageHandler();
        handler.AddMempool(AddressA, []);
        handler.AddChainPage(
            AddressA,
            null,
            [
                CreateTransactionJson("oldest", blockTime: BlockTime - 2_000),
                CreateTransactionJson("middle", blockTime: BlockTime - 1_000),
                CreateTransactionJson("newest"),
            ]
        );

        var service = CreateService(handler);
        var wallet = CreateWallet(AddressA);

        var transactions = await service.GetTransactionsAsync(wallet);

        Assert.Equal(
            ["newest", "middle", "oldest"],
            transactions.Select(transaction => transaction.TransactionHash.Value)
        );
    }

    [Fact]
    public async Task GetTransactionsAsync_SameTransactionPendingAndConfirmed_UsesConfirmedBlockTime()
    {
        var handler = new StubHttpMessageHandler();
        var pending = CreateTransactionJson("shared-tx", confirmed: false, blockTime: 0);
        var confirmed = CreateTransactionJson("shared-tx");

        handler.AddMempool(AddressA, [pending]);
        handler.AddChainPage(AddressA, null, []);
        handler.AddMempool(AddressB, []);
        handler.AddChainPage(AddressB, null, [confirmed]);

        var service = CreateService(handler);
        var wallet = CreateWallet(AddressA, AddressB);

        var transaction = Assert.Single(await service.GetTransactionsAsync(wallet));

        Assert.Equal(BlockchainTransactionStatus.Confirmed, transaction.Status);
        Assert.Equal(DateTimeOffset.FromUnixTimeSeconds(BlockTime), transaction.Timestamp);
    }

    [Fact]
    public async Task GetTransactionsAsync_WhenHistoricalPriceIsUnavailable_StillReturnsTransaction()
    {
        var handler = new StubHttpMessageHandler();
        handler.AddMempool(AddressA, []);
        handler.AddChainPage(AddressA, null, [CreateTransactionJson("tx-1")]);

        var service = CreateService(handler, new MissingHistoricalBitcoinPriceProvider());
        var wallet = CreateWallet(AddressA);

        var transaction = Assert.Single(await service.GetTransactionsAsync(wallet));

        Assert.Equal("tx-1", transaction.TransactionHash.Value);
        Assert.Equal(0m, transaction.FiatAmountInUsd.Amount);
        Assert.True(transaction.BtcAmount.Amount > 0);
    }

    [Fact]
    public async Task GetTransactionsAsync_AddressWithoutHistory_ReturnsEmpty()
    {
        var handler = new StubHttpMessageHandler();
        handler.AddNotFoundFor(AddressA);

        var service = CreateService(handler);
        var wallet = CreateWallet(AddressA);

        var transactions = await service.GetTransactionsAsync(wallet);

        Assert.Empty(transactions);
    }

    [Fact]
    public async Task GetCurrentBalanceAsync_SumsChainAndMempoolForEveryAddress()
    {
        var handler = new StubHttpMessageHandler();
        handler.AddAddressStats(AddressA, chainFunded: 50_000, chainSpent: 10_000, mempoolFunded: 2_000, mempoolSpent: 1_000);
        handler.AddAddressStats(AddressB, chainFunded: 20_000, chainSpent: 5_000, mempoolFunded: 0, mempoolSpent: 500);

        var service = CreateService(handler);
        var addresses = new BitcoinAddresses(
        [
            new BitcoinAddress(AddressA),
            new BitcoinAddress(AddressB),
        ]);

        var balance = await service.GetCurrentBalanceAsync(addresses);

        // (50,000 - 10,000 + 2,000 - 1,000) + (20,000 - 5,000 + 0 - 500)
        Assert.Equal(BitcoinAmount.FromSatoshis(55_500), balance);
    }

    private static BitcoinBlockchainService CreateService(
        StubHttpMessageHandler handler,
        IHistoricalBitcoinPriceProvider? priceProvider = null
    )
    {
        var httpClient = new HttpClient(handler)
        {
            BaseAddress = new Uri("https://blockstream.info/api/"),
        };

        return new BitcoinBlockchainService(
            httpClient,
            NullLogger<BitcoinBlockchainService>.Instance,
            priceProvider ?? new StubHistoricalBitcoinPriceProvider()
        );
    }

    private static IBitcoinWallet CreateWallet(params string[] addresses) =>
        BitcoinWallet.Create(
            new PortfolioId(Guid.NewGuid()),
            BitcoinAddresses.From(addresses),
            new WalletName("Wallet")
        );

    private static string CreateTransactionJson(
        string txid,
        bool confirmed = true,
        long blockTime = BlockTime,
        string inputAddress = ExternalAddress,
        long inputValue = 1_000,
        IReadOnlyCollection<(string Address, long Value)>? outputs = null
    )
    {
        var transaction = new
        {
            txid,
            version = 2,
            locktime = 0,
            vin = new[]
            {
                new
                {
                    txid = "previous",
                    vout = 0,
                    prevout = new
                    {
                        scriptpubkey = "00",
                        scriptpubkey_asm = "",
                        scriptpubkey_type = "pubkeyhash",
                        scriptpubkey_address = inputAddress,
                        value = inputValue,
                    },
                    scriptsig = "",
                    scriptsig_asm = "",
                    witness = Array.Empty<string>(),
                    is_coinbase = false,
                    sequence = 0,
                },
            },
            vout = (outputs ?? [(AddressA, inputValue - 100)]).Select(output => new
            {
                scriptpubkey = "00",
                scriptpubkey_asm = "",
                scriptpubkey_type = "pubkeyhash",
                scriptpubkey_address = output.Address,
                value = output.Value,
            }),
            size = 100,
            weight = 400,
            fee = 100,
            status = new
            {
                confirmed,
                block_height = confirmed ? 1 : 0,
                block_hash = confirmed ? "hash" : string.Empty,
                block_time = blockTime,
            },
        };

        return JsonSerializer.Serialize(transaction);
    }

    private sealed class StubHttpMessageHandler : HttpMessageHandler
    {
        private readonly Dictionary<string, string> _responses = new(StringComparer.OrdinalIgnoreCase);

        public List<string> Requests { get; } = [];

        public void AddMempool(string address, IEnumerable<string> transactions) =>
            _responses[MempoolPath(address)] = $"[{string.Join(",", transactions)}]";

        public void AddChainPage(string address, string? lastSeenTxid, IEnumerable<string> transactions) =>
            _responses[ChainPath(address, lastSeenTxid)] = $"[{string.Join(",", transactions)}]";

        public void AddNotFoundFor(string address)
        {
            _responses[MempoolPath(address)] = string.Empty;
            _responses[ChainPath(address, null)] = string.Empty;
        }

        public void AddAddressStats(
            string address,
            long chainFunded,
            long chainSpent,
            long mempoolFunded,
            long mempoolSpent
        )
        {
            _responses[AddressPath(address)] = JsonSerializer.Serialize(
                new
                {
                    address,
                    chain_stats = new
                    {
                        funded_txo_count = 1,
                        funded_txo_sum = chainFunded,
                        spent_txo_count = 1,
                        spent_txo_sum = chainSpent,
                        tx_count = 2,
                    },
                    mempool_stats = new
                    {
                        funded_txo_count = 1,
                        funded_txo_sum = mempoolFunded,
                        spent_txo_count = 1,
                        spent_txo_sum = mempoolSpent,
                        tx_count = 2,
                    },
                }
            );
        }

        protected override Task<HttpResponseMessage> SendAsync(
            HttpRequestMessage request,
            CancellationToken cancellationToken
        )
        {
            var path = request.RequestUri!.PathAndQuery;
            Requests.Add(path);

            if (_responses.TryGetValue(path, out var body) && body.Length > 0)
            {
                return Task.FromResult(
                    new HttpResponseMessage(HttpStatusCode.OK)
                    {
                        Content = new StringContent(body, Encoding.UTF8, "application/json"),
                    }
                );
            }

            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.NotFound));
        }

        private static string AddressPath(string address) =>
            $"/api/address/{Uri.EscapeDataString(address)}";

        private static string MempoolPath(string address) =>
            $"{AddressPath(address)}/txs/mempool";

        private static string ChainPath(string address, string? lastSeenTxid) =>
            lastSeenTxid is null
                ? $"{AddressPath(address)}/txs/chain"
                : $"{AddressPath(address)}/txs/chain/{lastSeenTxid}";
    }

    private sealed class MissingHistoricalBitcoinPriceProvider : IHistoricalBitcoinPriceProvider
    {
        public Task<IBitcoinPrice> GetHistoricalPriceOnDateAsync(
            FiatCurrency fiatCurrency,
            DateOnly date,
            CancellationToken cancellationToken = default
        ) => Task.FromException<IBitcoinPrice>(new KeyNotFoundException(date.ToString()));

        public Task<Dictionary<DateOnly, IBitcoinPrice>> GetHistoricalPriceOfDateIntervalAsync(
            FiatCurrency fiatCurrency,
            DateOnly startDate,
            DateOnly endDate,
            CancellationToken cancellationToken = default
        ) =>
            Task.FromException<Dictionary<DateOnly, IBitcoinPrice>>(
                new KeyNotFoundException(startDate.ToString())
            );
    }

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
