using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Hodler.ApiService.Portfolios;
using Hodler.Application.Portfolios.Commands.ConnectBitcoinWallet;
using Hodler.Application.Portfolios.Commands.DisconnectBitcoinWallet;
using Hodler.Application.Portfolios.Commands.SyncBitcoinWallet;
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
    public async Task ConnectBitcoinWalletAsync_MapsTheBrandIntoTheCommand()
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

        // The avatar is custom, yet the wallet brand travels alongside it.
        var result = await controller.ConnectBitcoinWalletAsync(
            new ConnectBitcoinWalletRequest(
                "Wallet",
                [AddressA],
                "3",
                "#2E1065",
                Brand: "brand:ledger"
            )
        );

        Assert.IsType<OkResult>(result);
        var command = Assert.IsType<ConnectBitcoinWalletCommand>(sentRequest);
        Assert.Equal("brand:ledger", command.Brand?.Value);
        Assert.Equal("3", command.Avatar.Icon.Value);
    }

    [Fact]
    public async Task ConnectBitcoinWalletAsync_WithANonBrandIcon_ReturnsBadRequest()
    {
        var mediator = new Mock<IMediator>();
        var controller = CreateController(mediator.Object);

        var result = await controller.ConnectBitcoinWalletAsync(
            new ConnectBitcoinWalletRequest("Wallet", [AddressA], "3", "#2E1065", Brand: "3")
        );

        var badRequest = Assert.IsType<BadRequestObjectResult>(result);
        Assert.IsType<string>(badRequest.Value);
        mediator.Verify(
            x => x.Send(It.IsAny<IRequest<DomainResult>>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
    }

    [Fact]
    public async Task ConnectBitcoinWalletAsync_WithWatchOnlyDescriptor_DerivesThePrimaryAddress()
    {
        const string descriptor =
            "wpkh([73c5da0a/84'/0'/0']xpub6CatWdiZiodmUeTDp8LT5or8nmbKNcuyvz7WyksVFkKB4RHwCD3XyuvPEbvqAQY3rAPshWcMLoP2fMFMKHPJ4ZeZXYVUhLv1VMrjPC7PW6V/<0;1>/*)";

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
            new ConnectBitcoinWalletRequest("BitBox Wallet", [descriptor], "0", "#F7931A")
        );

        Assert.IsType<OkResult>(result);
        var command = Assert.IsType<ConnectBitcoinWalletCommand>(sentRequest);
        Assert.NotNull(command.Descriptor);
        Assert.Equal(descriptor, command.Descriptor!.Value);
        Assert.Equal(
            "bc1qcr8te4kr609gcawutmrza0j4xv80jy8z306fyu",
            command.Addresses.Primary.Value
        );
        Assert.Single(command.Addresses);
    }

    [Fact]
    public async Task ConnectBitcoinWalletAsync_WithRealBitBoxDescriptor_DerivesThePrimaryAddress()
    {
        const string descriptor =
            "wpkh([c576ac8b/84'/0'/0']xpub6CmVKLQ79uZ24oUy5XU5shEzbEJha8LxC5nvDWMpau8VACGuE8ZHi9J7QbMh7RELodFZiXGPzwwuY4uiVPtnALmyHKVKk7VQzHXYHzBiRcV/<0;1>/*)#hknpzeeu";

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
            new ConnectBitcoinWalletRequest("BitBox Wallet", [descriptor], "0", "#F7931A")
        );

        Assert.IsType<OkResult>(result);
        var command = Assert.IsType<ConnectBitcoinWalletCommand>(sentRequest);
        Assert.NotNull(command.Descriptor);
        Assert.Equal(
            "bc1qhlx7s0lpn965a4gx7n2nvsrz80aazwa8u36nsf",
            command.Addresses.Primary.Value
        );
    }

    [Fact]
    public async Task ConnectBitcoinWalletAsync_WithMalformedDescriptor_ReturnsDescriptiveBadRequest()
    {
        var mediator = new Mock<IMediator>();
        var controller = CreateController(mediator.Object);

        var result = await controller.ConnectBitcoinWalletAsync(
            new ConnectBitcoinWalletRequest("Wallet", ["wpkh(broken"], "0", "#2E1065")
        );

        var badRequest = Assert.IsType<BadRequestObjectResult>(result);
        Assert.Contains("could not be parsed", badRequest.Value?.ToString());
        mediator.Verify(
            x => x.Send(It.IsAny<IRequest<DomainResult>>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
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

        var badRequest = Assert.IsType<BadRequestObjectResult>(result);
        Assert.Equal("Invalid Bitcoin address format.", badRequest.Value);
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

    [Fact]
    public async Task SyncWalletAsync_MapsTheAuthenticatedUserAndWalletIntoTheCommand()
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

        var result = await controller.SyncWalletAsync(walletId);

        Assert.IsType<AcceptedResult>(result);
        var command = Assert.IsType<SyncBitcoinWalletCommand>(sentRequest);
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
