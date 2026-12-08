using Hodler.ApiService.Market;
using Hodler.Application.BitcoinNews.Queries.GetBitcoinNews;
using Hodler.Application.BitcoinPrices.Queries.CurrentBitcoinPrice;
using Hodler.Application.BitcoinPrices.Queries.MarketSentiment;
using Hodler.Contracts.BitcoinNews;
using Hodler.Contracts.BitcoinPrices;
using Hodler.Domain.BitcoinNews.Models;
using Hodler.Domain.BitcoinPrices.Models;
using MediatR;
using Microsoft.AspNetCore.Mvc;
using ContractFiatCurrency = Hodler.Contracts.Shared.FiatCurrency;
using FiatAmountDto = Hodler.Contracts.Shared.FiatAmountDto;
using DomainFiatAmount = Hodler.Domain.Shared.Models.FiatAmount;
using DomainFiatCurrency = Hodler.Domain.Shared.Models.FiatCurrency;

namespace Hodler.ApiService.Tests.Market;

public class MarketControllerTests
{
    private static readonly DateTimeOffset UpdatedAt = new(2026, 12, 2, 0, 0, 0, TimeSpan.Zero);

    [Fact]
    public async Task GetCurrentBitcoinPriceAsync_ReturnsTheTickerInTheRequestedCurrency()
    {
        var mediator = new Mock<IMediator>();
        mediator
            .Setup(x =>
                x.Send(It.IsAny<CurrentBitcoinPriceQuery>(), It.IsAny<CancellationToken>())
            )
            .ReturnsAsync(new DomainFiatAmount(93456.78m, DomainFiatCurrency.Euro));

        var controller = new MarketController(mediator.Object);

        var result = await controller.GetCurrentBitcoinPriceAsync(
            ContractFiatCurrency.Euro,
            CancellationToken.None
        );

        var dto = Assert.IsType<FiatAmountDto>(
            Assert.IsType<OkObjectResult>(result).Value
        );
        Assert.Equal(93456.78m, dto.Amount);
        Assert.Equal(ContractFiatCurrency.Euro, dto.FiatCurrency);

        mediator.Verify(x =>
            x.Send(
                It.Is<CurrentBitcoinPriceQuery>(query =>
                    query.FiatCurrency.Id == DomainFiatCurrency.Euro.Id
                ),
                It.IsAny<CancellationToken>()
            )
        );
    }

    [Fact]
    public async Task GetCurrentBitcoinPriceAsync_WhenTheCurrencyIsUnknown_ReturnsBadRequest()
    {
        var mediator = new Mock<IMediator>();
        var controller = new MarketController(mediator.Object);

        var result = await controller.GetCurrentBitcoinPriceAsync(
            (ContractFiatCurrency)99,
            CancellationToken.None
        );

        Assert.IsType<BadRequestObjectResult>(result);
        mediator.Verify(
            x =>
                x.Send(
                    It.IsAny<CurrentBitcoinPriceQuery>(),
                    It.IsAny<CancellationToken>()
                ),
            Times.Never
        );
    }

    [Fact]
    public async Task GetMarketSentimentAsync_ReturnsTheCachedReading()
    {
        var mediator = new Mock<IMediator>();
        mediator
            .Setup(x => x.Send(It.IsAny<MarketSentimentQuery>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(
                MarketSentimentReading.FromReading(
                    88,
                    UpdatedAt,
                    UpdatedAt.AddHours(12)
                )
            );

        var controller = new MarketController(mediator.Object);

        var result = await controller.GetMarketSentimentAsync(CancellationToken.None);

        var dto = Assert.IsType<MarketSentimentDto>(
            Assert.IsType<OkObjectResult>(result).Value
        );
        Assert.Equal(88, dto.Value);
        Assert.Equal(
            Hodler.Contracts.BitcoinPrices.MarketSentimentBand.ExtremeGreed,
            dto.Band
        );
        Assert.Equal(UpdatedAt, dto.UpdatedAt);
        Assert.Equal(UpdatedAt.AddHours(12), dto.NextUpdateAt);
    }

    [Fact]
    public async Task GetMarketSentimentAsync_WhenTheIndexIsUnavailable_ReturnsNoContent()
    {
        var mediator = new Mock<IMediator>();
        mediator
            .Setup(x => x.Send(It.IsAny<MarketSentimentQuery>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync((MarketSentimentReading?)null);

        var controller = new MarketController(mediator.Object);

        var result = await controller.GetMarketSentimentAsync(CancellationToken.None);

        Assert.IsType<NoContentResult>(result);
    }

    [Fact]
    public async Task GetBitcoinNewsAsync_ReturnsTheMergedHeadlines()
    {
        var mediator = new Mock<IMediator>();
        IReadOnlyList<BitcoinNewsArticle> articles =
        [
            new(
                "Bitcoin breaks a record",
                "https://cointelegraph.com/news/bitcoin-breaks-a-record",
                "Cointelegraph",
                UpdatedAt,
                "The price moved."
            ),
        ];
        mediator
            .Setup(x => x.Send(It.IsAny<GetBitcoinNewsQuery>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(articles);

        var controller = new MarketController(mediator.Object);

        var result = await controller.GetBitcoinNewsAsync(CancellationToken.None);

        var dto = Assert.IsType<BitcoinNewsDto>(
            Assert.IsType<OkObjectResult>(result).Value
        );
        var article = Assert.Single(dto.Articles);
        Assert.Equal("Bitcoin breaks a record", article.Title);
        Assert.Equal("Cointelegraph", article.Source);
        Assert.Equal(UpdatedAt, article.PublishedAt);
        Assert.Equal("The price moved.", article.Summary);
    }

    [Fact]
    public async Task GetBitcoinNewsAsync_WhenNoFeedCouldBeRead_ReturnsAnEmptyList()
    {
        var mediator = new Mock<IMediator>();
        mediator
            .Setup(x => x.Send(It.IsAny<GetBitcoinNewsQuery>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync([]);

        var controller = new MarketController(mediator.Object);

        var result = await controller.GetBitcoinNewsAsync(CancellationToken.None);

        var dto = Assert.IsType<BitcoinNewsDto>(
            Assert.IsType<OkObjectResult>(result).Value
        );
        Assert.Empty(dto.Articles);
    }
}
