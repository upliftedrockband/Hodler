using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Hodler.ApiService.Users;
using Hodler.Contracts.Users.AddApiKey;
using MediatR;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace Hodler.ApiService.Tests.Users;

public class UserSettingsControllerTests
{
    [Fact]
    public async Task AddApiKey_RejectsAnExchangeHodlerCannotImport()
    {
        var mediator = new Mock<IMediator>();

        var controller = CreateController(mediator.Object);

        var result = await controller.AddApiKey(
            new AddApiKeyRequestContract
            {
                ApiKeyName = "OKX",
                ApiKeyValue = "api-key",
                Secret = "secret",
                Passphrase = "passphrase",
            },
            CancellationToken.None
        );

        var badRequest = Assert.IsType<BadRequestObjectResult>(result);
        Assert.Contains("OKX", Assert.IsType<string>(badRequest.Value));
        mediator.Verify(
            x => x.Send(It.IsAny<IRequest<bool>>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
    }

    [Fact]
    public async Task AddApiKey_AcceptsASupportedExchange()
    {
        var mediator = new Mock<IMediator>();
        mediator
            .Setup(x => x.Send(It.IsAny<IRequest<bool>>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(true);

        var controller = CreateController(mediator.Object);

        var result = await controller.AddApiKey(
            new AddApiKeyRequestContract
            {
                ApiKeyName = "Binance",
                ApiKeyValue = "api-key",
                Secret = "secret",
            },
            CancellationToken.None
        );

        Assert.IsType<OkObjectResult>(result);
    }

    private static UserSettingsController CreateController(IMediator mediator)
    {
        var controller = new UserSettingsController(mediator);
        var userId = Guid.NewGuid();
        controller.ControllerContext = new ControllerContext
        {
            HttpContext = new DefaultHttpContext
            {
                User = new ClaimsPrincipal(
                    new ClaimsIdentity(
                        [new Claim(JwtRegisteredClaimNames.Sub, userId.ToString())],
                        "Test"
                    )
                ),
            },
        };

        return controller;
    }
}
