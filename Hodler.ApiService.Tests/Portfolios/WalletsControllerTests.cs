using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Hodler.ApiService.Portfolios;
using Hodler.Application.Portfolios.Commands.ConnectBitcoinWallet;
using Hodler.Application.Portfolios.Commands.DisconnectBitcoinWallet;
using Hodler.Contracts.Portfolios.Wallets;
using Hodler.Domain.Portfolios.Models.BitcoinWallets;
using Hodler.Domain.Shared.Results;
using MediatR;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using DomainResult = Hodler.Domain.Shared.Results.IResult;

namespace Hodler.ApiService.Tests.Portfolios;

public class WalletsControllerTests
{
    private const string AddressA = "1BoatSLRHtKNngkdXEeobR76b53LETtpyT";
    private const string AddressB = "1A1zP1eP5QGefi2DMPTfTL5SLmv7DivfNa";

    [Fact]
    public async Task ConnectBitcoinWalletAsync_MapsEveryAddressIntoTheCommand()
    {
        var mediator = new Mock<IMediator>();
        IRequest<DomainResult>? sentRequest = null;
        mediator
            .Setup(x => x.Send(It.IsAny<IRequest<DomainResult>>(), It.IsAny<CancellationToken>()))
            .Callback<IRequest<DomainResult>, CancellationToken>(
                (request, _) => sentRequest = request
            )
            .ReturnsAsync(new SuccessResult());

        var controller = CreateController(mediator.Object);

        var result = await controller.ConnectBitcoinWalletAsync(
            new ConnectBitcoinWalletRequest(
                "Wallet",
                [AddressA, AddressB],
                "0",
                "#2E1065"
            )
        );

        Assert.IsType<OkResult>(result);
        var command = Assert.IsType<ConnectBitcoinWalletCommand>(sentRequest);
        Assert.Equal([AddressA, AddressB], command.Addresses.Select(address => address.Value));
        Assert.Equal(AddressA, command.Addresses.Primary.Value);
    }

    [Fact]
    public async Task ConnectBitcoinWalletAsync_WithNoAddresses_ReturnsBadRequest()
    {
        var mediator = new Mock<IMediator>();
        var controller = CreateController(mediator.Object);

        var result = await controller.ConnectBitcoinWalletAsync(
            new ConnectBitcoinWalletRequest("Wallet", [], "0", "#2E1065")
        );

        var badRequest = Assert.IsType<BadRequestObjectResult>(result);
        Assert.Equal("Invalid request data.", badRequest.Value);
        mediator.Verify(
            x => x.Send(It.IsAny<IRequest<DomainResult>>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
    }

    [Fact]
    public async Task ConnectBitcoinWalletAsync_WithInvalidAddress_ReturnsBadRequest()
    {
        var mediator = new Mock<IMediator>();
        var controller = CreateController(mediator.Object);

        var result = await controller.ConnectBitcoinWalletAsync(
            new ConnectBitcoinWalletRequest("Wallet", ["not-an-address"], "0", "#2E1065")
        );

        Assert.IsType<BadRequestObjectResult>(result);
        mediator.Verify(
            x => x.Send(It.IsAny<IRequest<DomainResult>>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
    }

    [Fact]
    public async Task DisconnectWalletAsync_MapsTheAuthenticatedUserIntoTheCommand()
    {
        var mediator = new Mock<IMediator>();
        IRequest<DomainResult>? sentRequest = null;
        mediator
            .Setup(x => x.Send(It.IsAny<IRequest<DomainResult>>(), It.IsAny<CancellationToken>()))
            .Callback<IRequest<DomainResult>, CancellationToken>(
                (request, _) => sentRequest = request
            )
            .ReturnsAsync(new SuccessResult());

        var controller = CreateController(mediator.Object);
        var walletId = Guid.NewGuid();
        var expectedUserId = Guid.Parse(
            controller.HttpContext.User.FindFirst(JwtRegisteredClaimNames.Sub)!.Value
        );

        var result = await controller.DisconnectWalletAsync(walletId);

        Assert.IsType<NoContentResult>(result);
        var command = Assert.IsType<DisconnectBitcoinWalletCommand>(sentRequest);
        Assert.Equal(expectedUserId, command.UserId.Value);
        Assert.Equal(walletId, command.WalletId.Value);
    }

    private static WalletsController CreateController(IMediator mediator)
    {
        var controller = new WalletsController(mediator);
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
