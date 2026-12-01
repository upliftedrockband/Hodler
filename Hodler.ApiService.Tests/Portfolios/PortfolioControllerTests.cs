using Hodler.ApiService.Portfolios;
using Hodler.Application.BitcoinPrices.Queries.BitcoinPriceAtDate;
using Hodler.Contracts.Shared;
using Hodler.Domain.Shared.Models;
using MediatR;
using Microsoft.AspNetCore.Mvc;
using ContractFiatCurrency = Hodler.Contracts.Shared.FiatCurrency;
using DomainFiatCurrency = Hodler.Domain.Shared.Models.FiatCurrency;

namespace Hodler.ApiService.Tests.Portfolios;

public class PortfolioControllerTests
{
    [Fact]
    public async Task GetBitcoinPriceAsync_ReturnsThePriceForTheRequestedDateAndCurrency()
    {
        var date = new DateOnly(2024, 1, 31);
        var mediator = new Mock<IMediator>();
        IRequest<FiatAmount?>? sentRequest = null;
        mediator
            .Setup(x => x.Send(It.IsAny<IRequest<FiatAmount?>>(), It.IsAny<CancellationToken>()))
            .Callback<IRequest<FiatAmount?>, CancellationToken>((request, _) => sentRequest = request)
            .ReturnsAsync(new FiatAmount(63_000m, DomainFiatCurrency.Euro));

        var controller = new PortfolioController(mediator.Object);

        var result = await controller.GetBitcoinPriceAsync(
            date,
            ContractFiatCurrency.Euro,
            CancellationToken.None
        );

        var okResult = Assert.IsType<OkObjectResult>(result);
        var dto = Assert.IsType<FiatAmountDto>(okResult.Value);
        Assert.Equal(63_000m, dto.Amount);
        Assert.Equal(ContractFiatCurrency.Euro, dto.FiatCurrency);

        var sentQuery = Assert.IsType<BitcoinPriceAtDateQuery>(sentRequest);
        Assert.Same(DomainFiatCurrency.Euro, sentQuery.FiatCurrency);
        Assert.Equal(date, sentQuery.Date);
    }

    [Fact]
    public async Task GetBitcoinPriceAsync_WhenNoPriceIsAvailable_ReturnsNotFound()
    {
        var mediator = new Mock<IMediator>();
        mediator
            .Setup(x => x.Send(It.IsAny<BitcoinPriceAtDateQuery>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync((FiatAmount?)null);

        var controller = new PortfolioController(mediator.Object);

        var result = await controller.GetBitcoinPriceAsync(
            new DateOnly(2024, 1, 31),
            ContractFiatCurrency.UsDollar,
            CancellationToken.None
        );

        Assert.IsType<NotFoundResult>(result);
    }

    [Fact]
    public async Task GetBitcoinPriceAsync_WithAnUnknownCurrency_ReturnsBadRequest()
    {
        var mediator = new Mock<IMediator>();
        var controller = new PortfolioController(mediator.Object);

        var result = await controller.GetBitcoinPriceAsync(
            new DateOnly(2024, 1, 31),
            (ContractFiatCurrency)999,
            CancellationToken.None
        );

        Assert.IsType<BadRequestObjectResult>(result);
        mediator.Verify(
            x => x.Send(It.IsAny<BitcoinPriceAtDateQuery>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
    }
}
