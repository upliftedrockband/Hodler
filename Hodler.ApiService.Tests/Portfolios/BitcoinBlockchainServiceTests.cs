using System.Net;
using System.Net.Http.Headers;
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
/// Unit coverage for Esplora pagination, multi-address aggregation and timestamp handling.
/// The live API is covered separately in <see cref="BitcoinBlockchainServiceIntegrationTests"/>.
/// </summary>
public class BitcoinBlockchainServiceTests
{
    private const string AddressA = "1BoatSLRHtKNngkdXEeobR76b53LETtpyT";
    private const string AddressB = "1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa";
    private const string ExternalAddress = "3J98t1WpEZ73CNmQviecrnyiWrnqRhWNLy";
    private const string Xpub =
        "xpub6CatWdiZiodmUeTDp8LT5or8nmbKNcuyvz7WyksVFkKB4RHwCD3XyuvPEbvqAQY3rAPshWcMLoP2fMFMKHPJ4ZeZXYVUhLv1VMrjPC7PW6V";
    private const long BlockTime = 1_700_000_000;

    [Fact]
    public async Task DiscoverAddressesAsync_ScansToTheGapLimitAndReturnsUsedAddresses()
    {
        var descriptor = WatchOnlyDescriptor.Parse(Xpub);
        var handler = new StubHttpMessageHandler();
        handler.AddAddressStats(descriptor.DeriveAddress(0, 1), chainTxCount: 1);
        handler.AddAddressStats(descriptor.DeriveAddress(1, 0), mempoolTxCount: 1);

        var service = CreateService(handler);

        var addresses = await service.DiscoverAddressesAsync(descriptor);

        // Receive: index 0 unused, 1 used, then 2..21 are the gap (22 scans).
        // Change: index 0 used, then 1..20 are the gap (21 scans).
        Assert.Equal(22 + 21, handler.Requests.Count);
        Assert.Equal(
            [
                descriptor.DeriveAddress(0, 0),
                descriptor.DeriveAddress(0, 1),
                descriptor.DeriveAddress(1, 0),
            ],
            addresses.Select(address => address.Value)
        );
        Assert.Equal(descriptor.PrimaryAddress, addresses.Primary.Value);
    }

    [Fact]
    public async Task GetTransactionsAsync_IgnoresExtraFieldsReturnedByMempoolSpace()
    {
        var handler = new StubHttpMessageHandler();
        var transactionJson = CreateTransactionJson("mempool-tx").Replace(
            "{",
            "{\"sigops\":4,"
        );
        handler.AddAddressStats(AddressA, mempoolTxCount: 1);
        handler.AddMempool(AddressA, [transactionJson]);

        var history = await CreateService(handler).GetTransactionsAsync(CreateWallet(AddressA));

        var transaction = Assert.Single(history.Transactions);
        Assert.Equal("mempool-tx", transaction.TransactionHash.Value);
        Assert.Contains(
            handler.Requests,
            request => request.EndsWith($"/address/{AddressA}/txs/mempool")
        );
    }

    [Fact]
    public async Task GetTransactionsAsync_FollowsPaginationUntilTheLastPage()
    {
        var handler = new StubHttpMessageHandler();
        var firstPage = Enumerable.Range(0, 25).Select(index => CreateTransactionJson($"tx-{index}")).ToList();
        var secondPage = Enumerable.Range(25, 25).Select(index => CreateTransactionJson($"tx-{index}")).ToList();
        var lastPage = Enumerable.Range(50, 3).Select(index => CreateTransactionJson($"tx-{index}")).ToList();

        handler.AddAddressStats(AddressA, chainTxCount: 53);
        handler.AddMempool(AddressA, []);
        handler.AddChainPage(AddressA, null, firstPage);
        handler.AddChainPage(AddressA, "tx-24", secondPage);
        handler.AddChainPage(AddressA, "tx-49", lastPage);

        var service = CreateService(handler);
        var wallet = CreateWallet(AddressA);

        var history = await service.GetTransactionsAsync(wallet);
        var transactions = history.Transactions;

        Assert.True(history.IsComplete);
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

        var transactions = (await service.GetTransactionsAsync(wallet)).Transactions;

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
        var transactions = (await service.GetTransactionsAsync(wallet)).Transactions;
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

        var mapped = Assert.Single((await service.GetTransactionsAsync(wallet)).Transactions);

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

        var transactions = (await service.GetTransactionsAsync(wallet)).Transactions;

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

        var transaction = Assert.Single((await service.GetTransactionsAsync(wallet)).Transactions);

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

        var transaction = Assert.Single((await service.GetTransactionsAsync(wallet)).Transactions);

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

        var history = await service.GetTransactionsAsync(wallet);

        Assert.True(history.IsComplete);
        Assert.Empty(history.Transactions);
    }

    [Fact]
    public async Task GetTransactionsAsync_WhenAddressHasNoActivity_SkipsMempoolAndChainRequests()
    {
        var handler = new StubHttpMessageHandler();
        handler.AddAddressStats(AddressA, chainTxCount: 0, mempoolTxCount: 0);

        var history = await CreateService(handler).GetTransactionsAsync(CreateWallet(AddressA));

        Assert.True(history.IsComplete);
        Assert.Empty(history.Transactions);
        Assert.Equal(
            [StubHttpMessageHandler.AddressPathFor(AddressA)],
            handler.Requests
        );
    }

    [Fact]
    public async Task Sync_ReusesAddressStatsAcrossDiscoveryBalanceAndHistory()
    {
        var descriptor = WatchOnlyDescriptor.Parse(Xpub);
        var usedAddress = descriptor.DeriveAddress(0, 1);
        var handler = new StubHttpMessageHandler();
        handler.AddAddressStats(usedAddress, chainTxCount: 1);
        handler.AddMempool(usedAddress, []);
        handler.AddChainPage(usedAddress, null, [CreateTransactionJson("used-tx")]);

        var service = CreateService(handler);
        var addresses = await service.DiscoverAddressesAsync(descriptor);
        await service.GetCurrentBalanceAsync(addresses);
        await service.GetTransactionsAsync(
            new BitcoinWallet(
                new BitcoinWalletId(Guid.NewGuid()),
                new PortfolioId(Guid.NewGuid()),
                addresses,
                new WalletName("Wallet"),
                BlockchainNetwork.BitcoinMainnet,
                DateTimeOffset.UtcNow,
                BitcoinAmount.Zero,
                []
            )
        );

        Assert.Equal(
            1,
            handler.Requests.Count(request =>
                request == StubHttpMessageHandler.AddressPathFor(usedAddress)
            )
        );
    }

    [Fact]
    public async Task GetCurrentBalanceAsync_WhenResponseBodyStalls_TimesOutRetriesAndSucceeds()
    {
        var handler = new StubHttpMessageHandler();
        handler.AddAddressStats(AddressA, chainFunded: 10_000);
        handler.StallNextResponseBody();

        var service = CreateService(
            handler,
            requestTimeout: TimeSpan.FromMilliseconds(50)
        );

        var balance = await service.GetCurrentBalanceAsync(
            BitcoinAddresses.From([AddressA])
        );

        Assert.Equal(BitcoinAmount.FromSatoshis(10_000), balance);
        Assert.Equal(2, handler.Requests.Count);
    }

    [Fact]
    public async Task GetTransactionsAsync_ImportsEveryPageReportedByTheAddress()
    {
        // 10,100 transactions = 404 Esplora pages, above the legacy 400-page ceiling.
        const int totalTransactions = 10_100;

        var handler = new StubHttpMessageHandler();
        handler.AddAddressStats(AddressA, chainTxCount: totalTransactions);
        handler.AddMempool(AddressA, []);

        string? cursor = null;
        for (var start = 0; start < totalTransactions; start += 25)
        {
            var count = Math.Min(25, totalTransactions - start);
            var page = Enumerable
                .Range(start, count)
                .Select(index => CreateTransactionJson($"tx-{index}"))
                .ToList();

            handler.AddChainPage(AddressA, cursor, page);
            cursor = $"tx-{start + count - 1}";
        }

        var service = CreateService(handler, maxTransactionsPerAddress: totalTransactions);
        var history = await service.GetTransactionsAsync(CreateWallet(AddressA));

        Assert.True(history.IsComplete);
        Assert.Equal(totalTransactions, history.Transactions.Count);
        Assert.Equal(
            totalTransactions,
            history.Transactions.Select(t => t.TransactionHash.Value).Distinct().Count()
        );
    }

    [Fact]
    public async Task GetTransactionsAsync_WhenAddressExceedsTheImportLimit_ImportsTheNewestAndReportsIncomplete()
    {
        const int onChainTransactions = 60;
        const int importLimit = 50;

        var handler = new StubHttpMessageHandler();
        handler.AddAddressStats(AddressA, chainTxCount: onChainTransactions);
        handler.AddMempool(AddressA, []);

        handler.AddChainPage(
            AddressA,
            null,
            Enumerable.Range(0, 25).Select(index => CreateTransactionJson($"tx-{index}")).ToList()
        );
        handler.AddChainPage(
            AddressA,
            "tx-24",
            Enumerable.Range(25, 25).Select(index => CreateTransactionJson($"tx-{index}")).ToList()
        );

        // 50 imported transactions = two pages, while the address reports 60.
        var service = CreateService(handler, maxTransactionsPerAddress: importLimit);
        var history = await service.GetTransactionsAsync(CreateWallet(AddressA));

        Assert.False(history.IsComplete);
        Assert.Equal(importLimit, history.Transactions.Count);
        Assert.Equal(onChainTransactions, history.OnChainTransactionCount);
        Assert.Equal(
            2,
            handler.Requests.Count(request => request.Contains("/txs/chain"))
        );
    }

    [Fact]
    public async Task GetTransactionsAsync_WhenEsploraIsRateLimited_RetriesThePage()
    {
        var chainPath = StubHttpMessageHandler.ChainPathFor(AddressA);

        var handler = new StubHttpMessageHandler();
        handler.AddAddressStats(AddressA, chainTxCount: 1);
        handler.AddMempool(AddressA, []);
        handler.AddChainPage(AddressA, null, [CreateTransactionJson("tx-0")]);
        handler.AddTransientFailures(chainPath, 2);

        var service = CreateService(handler);
        var history = await service.GetTransactionsAsync(CreateWallet(AddressA));

        Assert.True(history.IsComplete);
        Assert.Single(history.Transactions);
        Assert.Equal(3, handler.Requests.Count(request => request == chainPath));
    }

    [Fact]
    public async Task GetTransactionsAsync_WhenPriceProviderFails_DoesNotCallItOncePerDate()
    {
        var handler = new StubHttpMessageHandler();
        handler.AddAddressStats(AddressA, chainTxCount: 3);
        handler.AddMempool(AddressA, []);
        handler.AddChainPage(
            AddressA,
            null,
            [
                CreateTransactionJson("tx-0", blockTime: BlockTime - 200_000),
                CreateTransactionJson("tx-1", blockTime: BlockTime - 100_000),
                CreateTransactionJson("tx-2"),
            ]
        );

        var provider = new ThrowingCountingPriceProvider();
        var service = CreateService(handler, provider);

        var history = await service.GetTransactionsAsync(CreateWallet(AddressA));

        Assert.Equal(3, history.Transactions.Count);
        Assert.All(
            history.Transactions,
            transaction => Assert.Equal(0m, transaction.FiatAmountInUsd.Amount)
        );
        Assert.Equal(0, provider.DateCalls);
        Assert.InRange(provider.IntervalCalls, 1, 4);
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
        IHistoricalBitcoinPriceProvider? priceProvider = null,
        int maxTransactionsPerAddress = BitcoinBlockchainService.DefaultMaxTransactionsPerAddress,
        TimeSpan? requestTimeout = null
    )
    {
        var httpClient = new HttpClient(handler)
        {
            BaseAddress = new Uri("https://mempool.space/api/"),
        };

        return new BitcoinBlockchainService(
            httpClient,
            NullLogger<BitcoinBlockchainService>.Instance,
            priceProvider ?? new StubHistoricalBitcoinPriceProvider(),
            maxTransactionsPerAddress: maxTransactionsPerAddress,
            pageRequestIntervalMilliseconds: 0,
            requestTimeout: requestTimeout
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
        private readonly Dictionary<string, int> _transientFailures = new(StringComparer.OrdinalIgnoreCase);
        private bool _stallNextResponseBody;

        public List<string> Requests { get; } = [];

        public void AddTransientFailures(string path, int count) => _transientFailures[path] = count;

        public void StallNextResponseBody() => _stallNextResponseBody = true;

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
            long chainFunded = 0,
            long chainSpent = 0,
            long mempoolFunded = 0,
            long mempoolSpent = 0,
            long chainTxCount = 0,
            long mempoolTxCount = 0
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
                        tx_count = chainTxCount,
                    },
                    mempool_stats = new
                    {
                        funded_txo_count = 1,
                        funded_txo_sum = mempoolFunded,
                        spent_txo_count = 1,
                        spent_txo_sum = mempoolSpent,
                        tx_count = mempoolTxCount,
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

            if (_stallNextResponseBody)
            {
                _stallNextResponseBody = false;
                return Task.FromResult(
                    new HttpResponseMessage(HttpStatusCode.OK)
                    {
                        Content = new StreamContent(new StallingStream()),
                    }
                );
            }

            if (_transientFailures.TryGetValue(path, out var remaining) && remaining > 0)
            {
                _transientFailures[path] = remaining - 1;

                var failure = new HttpResponseMessage(HttpStatusCode.TooManyRequests);
                failure.Headers.RetryAfter = new RetryConditionHeaderValue(TimeSpan.Zero);

                return Task.FromResult(failure);
            }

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

        public static string AddressPathFor(string address) => AddressPath(address);

        private static string AddressPath(string address) =>
            $"/api/address/{Uri.EscapeDataString(address)}";

        private static string MempoolPath(string address) =>
            $"{AddressPath(address)}/txs/mempool";

        public static string ChainPathFor(string address) => ChainPath(address, null);

        private static string ChainPath(string address, string? lastSeenTxid) =>
            lastSeenTxid is null
                ? $"{AddressPath(address)}/txs/chain"
                : $"{AddressPath(address)}/txs/chain/{lastSeenTxid}";
    }

    private sealed class StallingStream : Stream
    {
        public override bool CanRead => true;
        public override bool CanSeek => false;
        public override bool CanWrite => false;
        public override long Length => throw new NotSupportedException();
        public override long Position
        {
            get => throw new NotSupportedException();
            set => throw new NotSupportedException();
        }

        public override int Read(byte[] buffer, int offset, int count) =>
            throw new NotSupportedException();

        public override async ValueTask<int> ReadAsync(
            Memory<byte> buffer,
            CancellationToken cancellationToken = default
        )
        {
            await Task.Delay(Timeout.Infinite, cancellationToken);
            return 0;
        }

        public override async Task<int> ReadAsync(
            byte[] buffer,
            int offset,
            int count,
            CancellationToken cancellationToken
        )
        {
            await Task.Delay(Timeout.Infinite, cancellationToken);
            return 0;
        }

        public override void Flush() { }

        public override long Seek(long offset, SeekOrigin origin) =>
            throw new NotSupportedException();

        public override void SetLength(long value) => throw new NotSupportedException();

        public override void Write(byte[] buffer, int offset, int count) =>
            throw new NotSupportedException();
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

    private sealed class ThrowingCountingPriceProvider : IHistoricalBitcoinPriceProvider
    {
        public int IntervalCalls { get; private set; }
        public int DateCalls { get; private set; }

        public Task<IBitcoinPrice> GetHistoricalPriceOnDateAsync(
            FiatCurrency fiatCurrency,
            DateOnly date,
            CancellationToken cancellationToken = default
        )
        {
            DateCalls++;
            return Task.FromException<IBitcoinPrice>(new KeyNotFoundException(date.ToString()));
        }

        public Task<Dictionary<DateOnly, IBitcoinPrice>> GetHistoricalPriceOfDateIntervalAsync(
            FiatCurrency fiatCurrency,
            DateOnly startDate,
            DateOnly endDate,
            CancellationToken cancellationToken = default
        )
        {
            IntervalCalls++;
            return Task.FromException<Dictionary<DateOnly, IBitcoinPrice>>(
                new KeyNotFoundException(startDate.ToString())
            );
        }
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
