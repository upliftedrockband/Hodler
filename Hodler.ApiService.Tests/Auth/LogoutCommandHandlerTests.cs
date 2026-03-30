using Hodler.Application.Users.Commands.Logout;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.DependencyInjection;
using Moq;

namespace Hodler.ApiService.Tests.Auth;

public class LogoutCommandHandlerTests
{
    private readonly Mock<IUserRepository> _userRepositoryMock;
    private readonly LogoutCommandHandler _handler;

    public LogoutCommandHandlerTests()
    {
        _userRepositoryMock = new Mock<IUserRepository>();

        var services = new ServiceCollection();
        services.AddSingleton<IUserRepository>(_userRepositoryMock.Object);
        var serviceProvider = services.BuildServiceProvider();

        _handler = new LogoutCommandHandler(serviceProvider);
    }

    [Fact]
    public async Task Handle_WithValidToken_ReturnsTrue()
    {
        // Arrange
        var userId = new UserId(Guid.NewGuid());
        var command = new LogoutCommand { RefreshToken = "valid-token", UserId = userId };

        _userRepositoryMock
            .Setup(r => r.DeleteRefreshTokenAsync("valid-token", userId, It.IsAny<CancellationToken>()))
            .ReturnsAsync(true);

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.True(result);
    }

    [Fact]
    public async Task Handle_WhenTokenNotFound_ReturnsFalse()
    {
        // Arrange
        var userId = new UserId(Guid.NewGuid());
        var command = new LogoutCommand { RefreshToken = "unknown-token", UserId = userId };

        _userRepositoryMock
            .Setup(r => r.DeleteRefreshTokenAsync("unknown-token", userId, It.IsAny<CancellationToken>()))
            .ReturnsAsync(false);

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.False(result);
    }

    [Fact]
    public async Task Handle_WhenDbThrows_PropagatesException()
    {
        // Arrange
        var userId = new UserId(Guid.NewGuid());
        var command = new LogoutCommand { RefreshToken = "token", UserId = userId };

        _userRepositoryMock
            .Setup(r => r.DeleteRefreshTokenAsync("token", userId, It.IsAny<CancellationToken>()))
            .ThrowsAsync(new Exception("DB error"));

        // Act & Assert
        await Assert.ThrowsAsync<Exception>(() => _handler.Handle(command, CancellationToken.None));
    }
}
