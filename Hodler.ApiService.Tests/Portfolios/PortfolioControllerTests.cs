using System.Security.Claims;
using Hodler.ApiService.Portfolios;
using Hodler.Application.BitcoinPrices.Queries.BitcoinPriceAtDate;
using Hodler.Application.BitcoinPrices.Queries.BitcoinPriceHistory;
using Hodler.Application.Portfolios.Commands.AddTransaction;
using Hodler.Contracts.Portfolios.AddTransaction;
using Hodler.Contracts.Portfolios.BitcoinPriceHistory;
using Hodler.Contracts.Shared;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.Portfolios.Models.Transactions;
using Hodler.Domain.Shared.Models;
using Hodler.Domain.Shared.Results;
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

    [Fact]
    public async Task GetBitcoinPriceHistoryAsync_ReturnsTheStoredClosesOfTheWindow()
    {
        var mediator = new Mock<IMediator>();
        IRequest<IReadOnlyCollection<IBitcoinPrice>>? sentRequest = null;
        IReadOnlyCollection<IBitcoinPrice> prices =
        [
            new BitcoinPrice(
                new DateOnly(2024, 1, 1),
                DomainFiatCurrency.Euro,
                new FiatAmount(42_000m, DomainFiatCurrency.Euro)
            ),
            new BitcoinPrice(
                new DateOnly(2024, 1, 2),
                DomainFiatCurrency.Euro,
                new FiatAmount(43_500m, DomainFiatCurrency.Euro)
            ),
        ];
        mediator
            .Setup(x =>
                x.Send(
                    It.IsAny<IRequest<IReadOnlyCollection<IBitcoinPrice>>>(),
                    It.IsAny<CancellationToken>()
                )
            )
            .Callback<IRequest<IReadOnlyCollection<IBitcoinPrice>>, CancellationToken>(
                (request, _) => sentRequest = request
            )
            .ReturnsAsync(prices);

        var controller = new PortfolioController(mediator.Object);

        var result = await controller.GetBitcoinPriceHistoryAsync(
            new DateOnly(2024, 1, 1),
            new DateOnly(2024, 1, 31),
            ContractFiatCurrency.Euro,
            CancellationToken.None
        );

        var okResult = Assert.IsType<OkObjectResult>(result);
        var points = Assert.IsAssignableFrom<
            IReadOnlyCollection<BitcoinPriceHistoryPointDto>
        >(okResult.Value);
        Assert.Collection(
            points,
            point =>
            {
                Assert.Equal(new DateOnly(2024, 1, 1), point.Date);
                Assert.Equal(42_000m, point.Price.Amount);
                Assert.Equal(ContractFiatCurrency.Euro, point.Price.FiatCurrency);
            },
            point =>
            {
                Assert.Equal(new DateOnly(2024, 1, 2), point.Date);
                Assert.Equal(43_500m, point.Price.Amount);
            }
        );

        Assert.NotNull(sentRequest);
        var sentQuery = Assert.IsType<BitcoinPriceHistoryQuery>(sentRequest);
        Assert.Same(DomainFiatCurrency.Euro, sentQuery.FiatCurrency);
        Assert.Equal(new DateOnly(2024, 1, 1), sentQuery.From);
        Assert.Equal(new DateOnly(2024, 1, 31), sentQuery.To);
    }

    [Fact]
    public async Task GetBitcoinPriceHistoryAsync_WithNoStoredClose_ReturnsAnEmptyList()
    {
        var mediator = new Mock<IMediator>();
        mediator
            .Setup(x => x.Send(It.IsAny<BitcoinPriceHistoryQuery>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(Array.Empty<IBitcoinPrice>());

        var controller = new PortfolioController(mediator.Object);

        var result = await controller.GetBitcoinPriceHistoryAsync(
            new DateOnly(2024, 1, 1),
            new DateOnly(2024, 1, 31),
            ContractFiatCurrency.Euro,
            CancellationToken.None
        );

        var okResult = Assert.IsType<OkObjectResult>(result);
        Assert.Empty(Assert.IsAssignableFrom<IReadOnlyCollection<BitcoinPriceHistoryPointDto>>(
            okResult.Value
        ));
    }

    [Fact]
    public async Task GetBitcoinPriceHistoryAsync_WithAReversedWindow_ReturnsBadRequest()
    {
        var mediator = new Mock<IMediator>();
        var controller = new PortfolioController(mediator.Object);

        var result = await controller.GetBitcoinPriceHistoryAsync(
            new DateOnly(2024, 2, 1),
            new DateOnly(2024, 1, 1),
            ContractFiatCurrency.Euro,
            CancellationToken.None
        );

        Assert.IsType<BadRequestObjectResult>(result);
        mediator.Verify(
            x => x.Send(It.IsAny<BitcoinPriceHistoryQuery>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
    }

    [Fact]
    public async Task GetBitcoinPriceHistoryAsync_WithAnOverlongWindow_ReturnsBadRequest()
    {
        var mediator = new Mock<IMediator>();
        var controller = new PortfolioController(mediator.Object);
        var from = new DateOnly(2020, 1, 1);

        var result = await controller.GetBitcoinPriceHistoryAsync(
            from,
            from.AddDays(BitcoinPriceHistoryQuery.MaxDays),
            ContractFiatCurrency.Euro,
            CancellationToken.None
        );

        Assert.IsType<BadRequestObjectResult>(result);
        mediator.Verify(
            x => x.Send(It.IsAny<BitcoinPriceHistoryQuery>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
    }

    [Fact]
    public async Task GetBitcoinPriceHistoryAsync_WithAnUnknownCurrency_ReturnsBadRequest()
    {
        var mediator = new Mock<IMediator>();
        var controller = new PortfolioController(mediator.Object);

        var result = await controller.GetBitcoinPriceHistoryAsync(
            new DateOnly(2024, 1, 1),
            new DateOnly(2024, 1, 31),
            (ContractFiatCurrency)999,
            CancellationToken.None
        );

        Assert.IsType<BadRequestObjectResult>(result);
        mediator.Verify(
            x => x.Send(It.IsAny<BitcoinPriceHistoryQuery>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
    }

    [Theory]
    [InlineData("not-a-guid", (int)TransactionSourceType.Wallet)]
    [InlineData("999", (int)TransactionSourceType.CryptoExchange)]
    [InlineData("1", (int)TransactionSourceType.Unknown + 99)]
    public async Task AddTransactionAsync_WithAnInvalidSource_ReturnsBadRequest(
        string identifier,
        int sourceType
    )
    {
        var mediator = new Mock<IMediator>();
        var controller = AuthenticatedController(mediator.Object);

        var result = await controller.AddTransactionAsync(
            AddRequest(
                new TransactionSourceDto
                {
                    Type = (TransactionSourceType)sourceType,
                    Identifier = identifier,
                    Name = "source",
                }
            ),
            CancellationToken.None
        );

        Assert.IsType<BadRequestObjectResult>(result);
        mediator.Verify(
            x => x.Send(It.IsAny<IRequest<IResult>>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
    }

    [Fact]
    public async Task AddTransactionAsync_WithAValidSource_SendsTheCommand()
    {
        var mediator = new Mock<IMediator>();
        mediator
            .Setup(x => x.Send(It.IsAny<IRequest<IResult>>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(new SuccessResult());
        var controller = AuthenticatedController(mediator.Object);

        var result = await controller.AddTransactionAsync(
            AddRequest(
                new TransactionSourceDto
                {
                    Type = TransactionSourceType.CryptoExchange,
                    Identifier = "1",
                    Name = "BitPanda",
                }
            ),
            CancellationToken.None
        );

        Assert.IsType<OkObjectResult>(result);
        mediator.Verify(
            x => x.Send(It.IsAny<AddTransactionCommand>(), It.IsAny<CancellationToken>()),
            Times.Once
        );
    }

    private static AddTransactionRequestContract AddRequest(TransactionSourceDto source) =>
        new()
        {
            Timestamp = DateTimeOffset.UnixEpoch,
            BitcoinAmount = 0.1m,
            FiatAmount = new FiatAmountDto
            {
                Amount = 1_000m,
                FiatCurrency = ContractFiatCurrency.UsDollar,
            },
            Type = TransactionType.Buy,
            TransactionSource = source,
        };

    private static PortfolioController AuthenticatedController(IMediator mediator)
    {
        var httpContext = new Microsoft.AspNetCore.Http.DefaultHttpContext
        {
            User = new ClaimsPrincipal(
                new ClaimsIdentity(
                    [
                        new Claim(
                            System.IdentityModel.Tokens.Jwt.JwtRegisteredClaimNames.Sub,
                            Guid.NewGuid().ToString()
                        ),
                    ],
                    "test"
                )
            ),
        };

        return new PortfolioController(mediator)
        {
            ControllerContext = new ControllerContext { HttpContext = httpContext },
        };
    }
}
