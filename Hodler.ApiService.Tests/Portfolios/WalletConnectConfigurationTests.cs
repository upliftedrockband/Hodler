using Hodler.ApiService.Configuration;
using Hodler.Application.WalletConnect;
using Hodler.Contracts.WalletConnect;
using MediatR;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace Hodler.ApiService.Tests.Portfolios;

public class WalletConnectConfigurationTests
{
    [Fact]
    public async Task Handler_ReturnsConfiguredProjectAndRelay()
    {
        var handler = new GetWalletConnectConfigurationQueryHandler(
            Options.Create(
                new WalletConnectOptions
                {
                    ProjectId = "  project-id  ",
                    RelayUrl = "  wss://relay.example.test  ",
                }
            ),
            NullLogger<GetWalletConnectConfigurationQueryHandler>.Instance
        );

        var configuration = await handler.Handle(
            new GetWalletConnectConfigurationQuery(),
            CancellationToken.None
        );

        Assert.Equal("project-id", configuration.ProjectId);
        Assert.Equal("wss://relay.example.test", configuration.RelayUrl);
    }

    [Fact]
    public async Task Handler_FallsBackToTheDefaultRelayWhenUnset()
    {
        var handler = new GetWalletConnectConfigurationQueryHandler(
            Options.Create(new WalletConnectOptions { ProjectId = "project-id", RelayUrl = " " }),
            NullLogger<GetWalletConnectConfigurationQueryHandler>.Instance
        );

        var configuration = await handler.Handle(
            new GetWalletConnectConfigurationQuery(),
            CancellationToken.None
        );

        Assert.Equal(WalletConnectOptions.DefaultRelayUrl, configuration.RelayUrl);
    }

    [Fact]
    public async Task Handler_RejectsAnInsecureRelayAndFallsBackToTheDefault()
    {
        var handler = new GetWalletConnectConfigurationQueryHandler(
            Options.Create(
                new WalletConnectOptions
                {
                    ProjectId = "project-id",
                    RelayUrl = "http://relay.example.test",
                }
            ),
            NullLogger<GetWalletConnectConfigurationQueryHandler>.Instance
        );

        var configuration = await handler.Handle(
            new GetWalletConnectConfigurationQuery(),
            CancellationToken.None
        );

        Assert.Equal(WalletConnectOptions.DefaultRelayUrl, configuration.RelayUrl);
    }

    [Fact]
    public async Task Handler_RejectsAnInvalidProjectId()
    {
        var handler = new GetWalletConnectConfigurationQueryHandler(
            Options.Create(
                new WalletConnectOptions
                {
                    ProjectId = "not a valid project id!",
                    RelayUrl = "wss://relay.example.test",
                }
            ),
            NullLogger<GetWalletConnectConfigurationQueryHandler>.Instance
        );

        var configuration = await handler.Handle(
            new GetWalletConnectConfigurationQuery(),
            CancellationToken.None
        );

        Assert.Empty(configuration.ProjectId);
    }

    [Fact]
    public async Task Controller_ReturnsPublicConfigurationDto()
    {
        var mediator = new Mock<IMediator>();
        mediator
            .Setup(x =>
                x.Send(
                    It.IsAny<GetWalletConnectConfigurationQuery>(),
                    It.IsAny<CancellationToken>()
                )
            )
            .ReturnsAsync(
                new WalletConnectConfiguration("project-id", "wss://relay.example.test")
            );

        var controller = new ConfigurationController(mediator.Object);
        var result = await controller.GetWalletConnectConfigurationAsync();

        var ok = Assert.IsType<OkObjectResult>(result);
        var dto = Assert.IsType<WalletConnectConfigurationDto>(ok.Value);
        Assert.Equal("project-id", dto.ProjectId);
        Assert.Equal("wss://relay.example.test", dto.RelayUrl);
    }
}
