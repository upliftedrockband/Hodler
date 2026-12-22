using System.Net;
using System.Text;
using System.Text.Json;
using Hodler.Application.Portfolios.Services.BitcoinBlockchain;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain.Portfolios.Models;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Models;
using Microsoft.Extensions.Logging;

namespace Hodler.ApiService.Tests.Portfolios;

public class BitcoinBlockchainServiceLoggingTests
{
    private const string Address = "bc1qsensitiveaddress000000000000000000000000";
    private const string Txid = "sensitive-txid-000000000000000000000000000000000000000000000000";

    [Fact]
    public async Task WalletCalls_LogNoAddressesTxidsDescriptorsOrRequestUris()
    {
        var logger = new CapturingLogger();
        var handler = new StubHandler(Address, Txid);
        var httpClient = new HttpClient(handler)
        {
            BaseAddress = new Uri("https://mempool.space/api/"),
        };
        var service = new BitcoinBlockchainService(
            httpClient,
            logger,
            new StubPriceProvider(),
            pageRequestIntervalMilliseconds: 0
        );
        var wallet = BitcoinWallet.Create(
            new PortfolioId(Guid.NewGuid()),
            BitcoinAddresses.From([Address]),
            new WalletName("Wallet")
        );

        _ = await service.GetTransactionsAsync(wallet);
        _ = await service.GetCurrentBalanceAsync(wallet.Addresses);

        var logText = string.Join("\n", logger.Messages);
        Assert.NotEmpty(logger.Messages);
        Assert.DoesNotContain(Address, logText, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain(Txid, logText, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("http", logText, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("/address/", logText, StringComparison.OrdinalIgnoreCase);
        Assert.DoesNotContain("/txs/", logText, StringComparison.OrdinalIgnoreCase);
    }

    private sealed class CapturingLogger : ILogger<BitcoinBlockchainService>
    {
        public List<string> Messages { get; } = [];

        public IDisposable? BeginScope<TState>(TState state)
            where TState : notnull => null;

        public bool IsEnabled(LogLevel logLevel) => true;

        public void Log<TState>(
            LogLevel logLevel,
            EventId eventId,
            TState state,
            Exception? exception,
            Func<TState, Exception?, string> formatter
        )
        {
            Messages.Add(formatter(state, exception));
        }
    }

    private sealed class StubHandler(string address, string txid) : HttpMessageHandler
    {
        private int _mempoolAttempts;

        protected override Task<HttpResponseMessage> SendAsync(
            HttpRequestMessage request,
            CancellationToken cancellationToken
        )
        {
            var path = request.RequestUri!.AbsolutePath;

            if (path.EndsWith($"/address/{Uri.EscapeDataString(address)}", StringComparison.Ordinal))
            {
                var stats = JsonSerializer.Serialize(
                    new
                    {
                        address,
                        chain_stats = new
                        {
                            funded_txo_count = 0,
                            funded_txo_sum = 0,
                            spent_txo_count = 0,
                            spent_txo_sum = 0,
                            tx_count = 1,
                        },
                        mempool_stats = new
                        {
                            funded_txo_count = 0,
                            funded_txo_sum = 0,
                            spent_txo_count = 0,
                            spent_txo_sum = 0,
                            tx_count = 0,
                        },
                    }
                );

                return Task.FromResult(Json(stats));
            }

            if (path.EndsWith("/txs/mempool", StringComparison.Ordinal))
            {
                _mempoolAttempts++;
                if (_mempoolAttempts == 1)
                    return Task.FromResult(new HttpResponseMessage(HttpStatusCode.TooManyRequests));

                return Task.FromResult(Json("[]"));
            }

            if (path.Contains("/txs/chain", StringComparison.Ordinal))
            {
                var transaction = JsonSerializer.Serialize(
                    new
                    {
                        txid,
                        version = 2,
                        locktime = 0,
                        vin = Array.Empty<object>(),
                        vout = Array.Empty<object>(),
                        size = 100,
                        weight = 400,
                        fee = 100,
                        status = new
                        {
                            confirmed = true,
                            block_height = 1,
                            block_hash = "hash",
                            block_time = 1_700_000_000,
                        },
                    }
                );
                return Task.FromResult(Json($"[{transaction}]"));
            }

            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.NotFound));
        }

        private static HttpResponseMessage Json(string body) =>
            new(HttpStatusCode.OK)
            {
                Content = new StringContent(body, Encoding.UTF8, "application/json"),
            };
    }

    private sealed class StubPriceProvider : IHistoricalBitcoinPriceProvider
    {
        public Task<IBitcoinPrice> GetHistoricalPriceOnDateAsync(
            FiatCurrency fiatCurrency,
            DateOnly date,
            CancellationToken cancellationToken = default
        ) => Task.FromResult<IBitcoinPrice>(new StubPrice(date, fiatCurrency));

        public Task<Dictionary<DateOnly, IBitcoinPrice>> GetHistoricalPriceOfDateIntervalAsync(
            FiatCurrency fiatCurrency,
            DateOnly startDate,
            DateOnly endDate,
            CancellationToken cancellationToken = default
        ) =>
            Task.FromResult(
                new Dictionary<DateOnly, IBitcoinPrice>
                {
                    [startDate] = new StubPrice(startDate, fiatCurrency),
                }
            );

        private sealed record StubPrice(DateOnly Date, FiatCurrency Currency) : IBitcoinPrice
        {
            public FiatAmount Price => new(50_000m, Currency);
            public FiatAmount? Open => null;
            public FiatAmount? High => null;
            public FiatAmount? Low => null;
            public FiatAmount Close => new(50_000m, Currency);
            public FiatAmount? Volume => null;

            public bool Equals(IBitcoinPrice? other) =>
                other is not null && Date == other.Date && Equals(Currency, other.Currency);

            public void OnBeforeStore() { }

            public void OnAfterStore() { }

            public DomainEventQueue DomainEventQueue { get; } = new();
        }
    }
}
