using System.Net;
using CryptoExchange.Net.Authentication;
using CryptoExchange.Net.Objects;
using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Services;
using Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Kraken;
using Kraken.Net.Enums;
using Kraken.Net.Interfaces.Clients;
using Kraken.Net.Interfaces.Clients.SpotApi;
using Kraken.Net.Objects.Models;
using Moq;

namespace Hodler.ApiService.Tests.Portfolios;

public class KrakenApiClientTests
{
    private readonly UserId _userId = new(Guid.NewGuid());

    [Fact]
    public async Task GetTransactionsAsync_StopsAtTheFirstShortPageInsteadOfTrustingCount()
    {
        // Arrange
        var offsets = new List<int>();
        var account = new Mock<IKrakenRestClientSpotApiAccount>();
        account
            .Setup(x => x.GetLedgerInfoAsync(
                It.IsAny<IEnumerable<string>?>(),
                It.IsAny<IEnumerable<LedgerEntryType>?>(),
                It.IsAny<DateTime?>(),
                It.IsAny<DateTime?>(),
                It.IsAny<int?>(),
                It.IsAny<string?>(),
                It.IsAny<CancellationToken>()))
            .ReturnsAsync((
                IEnumerable<string>? _,
                IEnumerable<LedgerEntryType>? _,
                DateTime? _,
                DateTime? _,
                int? offset,
                string? _,
                CancellationToken _
            ) =>
            {
                offsets.Add(offset ?? 0);
                return CreateLedgerPage(offset ?? 0);
            });

        var sut = CreateClient(account);

        // Act
        var transactions = await sut.GetTransactionsAsync(_userId, CancellationToken.None);

        // Assert: 50 + 50 + 10 ledger entries, two per trade.
        Assert.Equal(new[] { 0, 50, 100 }, offsets);
        Assert.Equal(55, transactions.Count);
    }

    [Fact]
    public async Task GetTransactionsAsync_DoesNotServeStaleCachedTrades()
    {
        // Arrange
        var requestCount = 0;
        var account = new Mock<IKrakenRestClientSpotApiAccount>();
        account
            .Setup(x => x.GetLedgerInfoAsync(
                It.IsAny<IEnumerable<string>?>(),
                It.IsAny<IEnumerable<LedgerEntryType>?>(),
                It.IsAny<DateTime?>(),
                It.IsAny<DateTime?>(),
                It.IsAny<int?>(),
                It.IsAny<string?>(),
                It.IsAny<CancellationToken>()))
            .ReturnsAsync((
                IEnumerable<string>? _,
                IEnumerable<LedgerEntryType>? _,
                DateTime? _,
                DateTime? _,
                int? offset,
                string? _,
                CancellationToken _
            ) =>
            {
                requestCount++;
                return CreateLedgerPage(offset ?? 0);
            });

        var sut = CreateClient(account);

        // Act
        await sut.GetTransactionsAsync(_userId, CancellationToken.None);
        var callsAfterFirstSync = requestCount;
        await sut.GetTransactionsAsync(_userId, CancellationToken.None);

        // Assert: an explicit resync always asks Kraken again.
        Assert.Equal(3, callsAfterFirstSync);
        Assert.Equal(6, requestCount);
    }

    [Fact]
    public void ProcessLedgerInfoEntries_NormalizesLegacyFiatAssetsAndKeepsAmountsPositive()
    {
        // Arrange: Kraken reports fiat assets as ZEUR/ZUSD and spend quantities as negative.
        var ledgerEntries = new List<KrakenLedgerEntry>
        {
            CreateEntry("L1", "R1", LedgerEntryType.Spend, "ZEUR", -1000m),
            CreateEntry("L2", "R1", LedgerEntryType.Receive, "XXBT", 0.02m),
            CreateEntry("L3", "R2", LedgerEntryType.Spend, "XXBT", -0.01m),
            CreateEntry("L4", "R2", LedgerEntryType.Receive, "ZUSD", 500m)
        };

        // Act
        var transactions = KrakenApiClient.ProcessLedgerInfoEntries(ledgerEntries);

        // Assert
        var buy = transactions.Single(x => x.Type == TransactionType.Buy);
        Assert.Equal(FiatCurrency.Euro.Id, buy.FiatAmount.FiatCurrency.Id);
        Assert.Equal(1000m, buy.FiatAmount.Amount);
        Assert.Equal(0.02m, buy.BtcAmount.Amount);
        Assert.Equal(50_000m, buy.MarketPrice.Amount);
        Assert.True(buy.TransactionSource.IsCryptoExchange(CryptoExchangeName.Kraken));

        var sell = transactions.Single(x => x.Type == TransactionType.Sell);
        Assert.Equal(FiatCurrency.UsDollar.Id, sell.FiatAmount.FiatCurrency.Id);
        Assert.Equal(500m, sell.FiatAmount.Amount);
        Assert.Equal(0.01m, sell.BtcAmount.Amount);
        Assert.Equal(50_000m, sell.MarketPrice.Amount);
    }

    private KrakenApiClient CreateClient(Mock<IKrakenRestClientSpotApiAccount> account)
    {
        var spotApi = new Mock<IKrakenRestClientSpotApi>();
        spotApi.SetupGet(x => x.Account).Returns(account.Object);

        var restClient = new Mock<IKrakenRestClient>();
        restClient.SetupGet(x => x.SpotApi).Returns(spotApi.Object);
        restClient.Setup(x => x.SetApiCredentials(It.IsAny<ApiCredentials>()));

        var userSettings = new Mock<IUserSettingsQueryService>();
        userSettings
            .Setup(x => x.GetApiKeyAsync(_userId, ApiKeyName.Kraken, It.IsAny<CancellationToken>()))
            .ReturnsAsync(
                new ApiKey(new ApiKeyId(Guid.NewGuid()), ApiKeyName.Kraken, "key", _userId, "secret")
            );

        return new KrakenApiClient(userSettings.Object, restClient.Object);
    }

    private static WebCallResult<KrakenLedgerPage> CreateLedgerPage(int offset)
    {
        var entryCount = offset < 100 ? KrakenApiClient.LedgerPageSize : 10;
        var ledger = new Dictionary<string, KrakenLedgerEntry>();

        for (var i = 0; i < entryCount; i += 2)
        {
            var index = offset + i;
            var referenceId = $"REF-{index:D5}";
            var timestamp = new DateTime(2025, 1, 1, 0, 0, 0, DateTimeKind.Utc).AddMinutes(index);

            ledger[$"L-{index:D5}-S"] = CreateEntry(
                $"L-{index:D5}-S",
                referenceId,
                LedgerEntryType.Spend,
                "ZEUR",
                -100m,
                timestamp
            );
            ledger[$"L-{index:D5}-R"] = CreateEntry(
                $"L-{index:D5}-R",
                referenceId,
                LedgerEntryType.Receive,
                "XXBT",
                0.002m,
                timestamp
            );
        }

        return new WebCallResult<KrakenLedgerPage>(
            HttpStatusCode.OK,
            [],
            TimeSpan.Zero,
            null,
            string.Empty,
            null,
            "https://api.kraken.test/0/private/Ledgers",
            string.Empty,
            HttpMethod.Post,
            [],
            ResultDataSource.Server,
            // Kraken returns 250000 on a full page; the sync must ignore it.
            new KrakenLedgerPage { Ledger = ledger, Count = entryCount == 50 ? 250_000 : offset + entryCount },
            null!
        );
    }

    private static KrakenLedgerEntry CreateEntry(
        string id,
        string referenceId,
        LedgerEntryType type,
        string asset,
        decimal quantity,
        DateTime? timestamp = null
    ) =>
        new()
        {
            Id = id,
            ReferenceId = referenceId,
            Timestamp = timestamp ?? new DateTime(2025, 1, 1, 0, 0, 0, DateTimeKind.Utc),
            Type = type,
            AssetClass = "currency",
            Asset = asset,
            Quantity = quantity
        };
}
