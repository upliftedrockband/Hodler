using Hodler.Application.Users.Commands.RefreshToken;
using Hodler.Domain.Token.Models;
using Hodler.Domain.Token.Services;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Hodler.Domain.Users.ValueObjects;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;
using Moq;

namespace Hodler.ApiService.Tests.Auth;

public class RefreshTokenCommandHandlerTests
{
    private readonly Mock<IUserRepository> _userRepositoryMock;
    private readonly Mock<ITokenService> _tokenServiceMock;
    private readonly JwtSettings _jwtSettings;
    private readonly RefreshTokenCommandHandler _handler;

    public RefreshTokenCommandHandlerTests()
    {
        _userRepositoryMock = new Mock<IUserRepository>();
        _tokenServiceMock = new Mock<ITokenService>();
        _jwtSettings = new JwtSettings
        {
            Secret = "TestSecretKeyAtLeast32CharactersLong1234567890",
            Issuer = "https://localhost:5469",
            Audience = "https://localhost:5469",
            ExpirationInMinutes = 15,
            ClockSkewMinutes = 5,
            RefreshTokenExpirationInDays = 7
        };

        // Build a service provider that the handler can resolve services from
        var services = new ServiceCollection();
        services.AddSingleton<IUserRepository>(_userRepositoryMock.Object);
        services.AddSingleton<ITokenService>(_tokenServiceMock.Object);
        services.AddSingleton(Options.Create(_jwtSettings));
        var serviceProvider = services.BuildServiceProvider();

        _handler = new RefreshTokenCommandHandler(serviceProvider);
    }

    [Fact]
    public async Task Handle_WithValidRefreshToken_ReturnsNewTokens()
    {
        // Arrange
        var userId = Guid.NewGuid();
        var user = CreateMockUser(userId);
        var command = new RefreshTokenCommand
        {
            RefreshToken = "valid-refresh-token",
            UserId = userId.ToString()
        };

        _userRepositoryMock
            .Setup(r => r.IsRefreshTokenValidAsync("valid-refresh-token", It.IsAny<UserId>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(true);

        _userRepositoryMock
            .Setup(r => r.FindByAsync(It.IsAny<UserId>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(user.Object);

        _tokenServiceMock.Setup(t => t.GenerateJwtToken(It.IsAny<IUser>())).Returns("new-jwt-token");
        _tokenServiceMock.Setup(t => t.GenerateRefreshToken()).Returns("new-refresh-token");

        _userRepositoryMock
            .Setup(r => r.UpdateRefreshTokenAsync(
                "valid-refresh-token", "new-refresh-token", It.IsAny<UserId>(),
                It.IsAny<DateTime>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(true);

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.NotNull(result);
        Assert.Equal("new-jwt-token", result.Token);
        Assert.Equal("new-refresh-token", result.RefreshToken);
        Assert.Equal(_jwtSettings.ExpirationInMinutes, result.TokenExpiresInByMinutes);
        Assert.Equal(_jwtSettings.RefreshTokenExpirationInDays, result.RefreshTokenExpiresInByDays);
    }

    [Fact]
    public async Task Handle_WithInvalidRefreshToken_ReturnsNull()
    {
        // Arrange
        var userId = Guid.NewGuid();
        var command = new RefreshTokenCommand
        {
            RefreshToken = "invalid-refresh-token",
            UserId = userId.ToString()
        };

        _userRepositoryMock
            .Setup(r => r.IsRefreshTokenValidAsync("invalid-refresh-token", It.IsAny<UserId>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(false);

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.Null(result);
    }

    [Fact]
    public async Task Handle_WithValidTokenButUserNotFound_ReturnsNull()
    {
        // Arrange
        var userId = Guid.NewGuid();
        var command = new RefreshTokenCommand
        {
            RefreshToken = "valid-refresh-token",
            UserId = userId.ToString()
        };

        _userRepositoryMock
            .Setup(r => r.IsRefreshTokenValidAsync("valid-refresh-token", It.IsAny<UserId>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(true);

        _userRepositoryMock
            .Setup(r => r.FindByAsync(It.IsAny<UserId>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync((IUser?)null);

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.Null(result);
    }

    [Fact]
    public async Task Handle_WhenUpdateRefreshTokenFails_ReturnsNull()
    {
        // Arrange
        var userId = Guid.NewGuid();
        var user = CreateMockUser(userId);
        var command = new RefreshTokenCommand
        {
            RefreshToken = "valid-refresh-token",
            UserId = userId.ToString()
        };

        _userRepositoryMock
            .Setup(r => r.IsRefreshTokenValidAsync("valid-refresh-token", It.IsAny<UserId>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(true);

        _userRepositoryMock
            .Setup(r => r.FindByAsync(It.IsAny<UserId>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(user.Object);

        _tokenServiceMock.Setup(t => t.GenerateJwtToken(It.IsAny<IUser>())).Returns("new-jwt-token");
        _tokenServiceMock.Setup(t => t.GenerateRefreshToken()).Returns("new-refresh-token");

        _userRepositoryMock
            .Setup(r => r.UpdateRefreshTokenAsync(
                "valid-refresh-token", "new-refresh-token", It.IsAny<UserId>(),
                It.IsAny<DateTime>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(false);

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.Null(result);
    }

    [Fact]
    public async Task Handle_RotatesRefreshToken()
    {
        // Arrange
        var userId = Guid.NewGuid();
        var user = CreateMockUser(userId);
        var command = new RefreshTokenCommand
        {
            RefreshToken = "old-refresh-token",
            UserId = userId.ToString()
        };

        _userRepositoryMock
            .Setup(r => r.IsRefreshTokenValidAsync("old-refresh-token", It.IsAny<UserId>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(true);

        _userRepositoryMock
            .Setup(r => r.FindByAsync(It.IsAny<UserId>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(user.Object);

        _tokenServiceMock.Setup(t => t.GenerateJwtToken(It.IsAny<IUser>())).Returns("jwt");
        _tokenServiceMock.Setup(t => t.GenerateRefreshToken()).Returns("new-refresh-token");

        _userRepositoryMock
            .Setup(r => r.UpdateRefreshTokenAsync(
                "old-refresh-token", "new-refresh-token", It.IsAny<UserId>(),
                It.IsAny<DateTime>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(true);

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert - verify old token is replaced with new one
        _userRepositoryMock.Verify(
            r => r.UpdateRefreshTokenAsync(
                "old-refresh-token", "new-refresh-token", It.IsAny<UserId>(),
                It.IsAny<DateTime>(), It.IsAny<CancellationToken>()),
            Times.Once);
    }

    [Fact]
    public async Task Handle_WithNoUserId_DerivesUserIdFromRefreshToken()
    {
        // Arrange - cookie-based flow where userId is not provided
        var userId = Guid.NewGuid();
        var user = CreateMockUser(userId);
        var command = new RefreshTokenCommand
        {
            RefreshToken = "valid-refresh-token",
            UserId = null
        };

        _userRepositoryMock
            .Setup(r => r.FindUserIdByRefreshTokenAsync("valid-refresh-token", It.IsAny<CancellationToken>()))
            .ReturnsAsync(userId.ToString());

        _userRepositoryMock
            .Setup(r => r.IsRefreshTokenValidAsync("valid-refresh-token", It.IsAny<UserId>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(true);

        _userRepositoryMock
            .Setup(r => r.FindByAsync(It.IsAny<UserId>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(user.Object);

        _tokenServiceMock.Setup(t => t.GenerateJwtToken(It.IsAny<IUser>())).Returns("new-jwt-token");
        _tokenServiceMock.Setup(t => t.GenerateRefreshToken()).Returns("new-refresh-token");

        _userRepositoryMock
            .Setup(r => r.UpdateRefreshTokenAsync(
                "valid-refresh-token", "new-refresh-token", It.IsAny<UserId>(),
                It.IsAny<DateTime>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(true);

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.NotNull(result);
        Assert.Equal("new-jwt-token", result.Token);
        _userRepositoryMock.Verify(
            r => r.FindUserIdByRefreshTokenAsync("valid-refresh-token", It.IsAny<CancellationToken>()),
            Times.Once);
    }

    [Fact]
    public async Task Handle_WithNoUserId_AndInvalidToken_ReturnsNull()
    {
        // Arrange - cookie-based flow where refresh token is not found
        var command = new RefreshTokenCommand
        {
            RefreshToken = "expired-refresh-token",
            UserId = null
        };

        _userRepositoryMock
            .Setup(r => r.FindUserIdByRefreshTokenAsync("expired-refresh-token", It.IsAny<CancellationToken>()))
            .ReturnsAsync((string?)null);

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.Null(result);
    }

    private static Mock<IUser> CreateMockUser(Guid? id = null)
    {
        var mockUser = new Mock<IUser>();
        var userId = new UserId(id ?? Guid.NewGuid());
        var userName = new UserName("testuser");
        var email = new EmailAddress("test@example.com");
        var phoneNumber = new PhoneNumber("+14155552671");
        var contactInfo = new ContactInfo(userName, phoneNumber, email);

        mockUser.Setup(u => u.Id).Returns(userId);
        mockUser.Setup(u => u.ContactInfo).Returns(contactInfo);

        return mockUser;
    }
}
