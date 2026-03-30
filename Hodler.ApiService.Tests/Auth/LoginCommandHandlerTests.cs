using Hodler.Application.Users.Commands.Login;
using Hodler.Domain.Token.Models;
using Hodler.Domain.Token.Services;
using Hodler.Domain.Users.AuthenticationResult;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Hodler.Domain.Users.ValueObjects;
using Microsoft.Extensions.Options;
using Moq;

namespace Hodler.ApiService.Tests.Auth;

public class LoginCommandHandlerTests
{
    private readonly Mock<IUserRepository> _userRepositoryMock;
    private readonly Mock<ITokenService> _tokenServiceMock;
    private readonly JwtSettings _jwtSettings;
    private readonly LoginCommandHandler _handler;

    public LoginCommandHandlerTests()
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
        var options = Options.Create(_jwtSettings);
        _handler = new LoginCommandHandler(_userRepositoryMock.Object, _tokenServiceMock.Object, options);
    }

    [Fact]
    public async Task Handle_WithValidEmail_ReturnsLoginResult()
    {
        // Arrange
        var user = CreateMockUser();
        var command = new LoginCommand { UserNameOrEmail = "test@example.com", Password = "Password123!" };

        _userRepositoryMock
            .Setup(r => r.CheckLoginCredentialsAsync(It.IsAny<EmailAddress>(), command.Password, It.IsAny<CancellationToken>()))
            .ReturnsAsync(user.Object);

        _tokenServiceMock.Setup(t => t.GenerateJwtToken(It.IsAny<IUser>())).Returns("jwt-token-string");
        _tokenServiceMock.Setup(t => t.GenerateRefreshToken()).Returns("refresh-token-string");

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.NotNull(result);
        Assert.Equal("jwt-token-string", result.Token);
        Assert.Equal("refresh-token-string", result.RefreshToken);
        Assert.Equal(_jwtSettings.ExpirationInMinutes, result.TokenExpiresInByMinutes);
        Assert.Equal(_jwtSettings.RefreshTokenExpirationInDays, result.RefreshTokenExpiresInByDays);
        Assert.Equal("test@example.com", result.Email);
        Assert.Equal("testuser", result.UserName);

        _userRepositoryMock.Verify(
            r => r.StoreRefreshTokenAsync("refresh-token-string", It.IsAny<DateTime>(), It.IsAny<UserId>(), It.IsAny<CancellationToken>()),
            Times.Once);
    }

    [Fact]
    public async Task Handle_WithValidUserName_ReturnsLoginResult()
    {
        // Arrange
        var user = CreateMockUser();
        var command = new LoginCommand { UserNameOrEmail = "testuser", Password = "Password123!" };

        _userRepositoryMock
            .Setup(r => r.CheckLoginCredentialsAsync(It.IsAny<UserName>(), command.Password, It.IsAny<CancellationToken>()))
            .ReturnsAsync(user.Object);

        _tokenServiceMock.Setup(t => t.GenerateJwtToken(It.IsAny<IUser>())).Returns("jwt-token-string");
        _tokenServiceMock.Setup(t => t.GenerateRefreshToken()).Returns("refresh-token-string");

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.NotNull(result);
        Assert.Equal("jwt-token-string", result.Token);
    }

    [Fact]
    public async Task Handle_WithInvalidCredentials_ReturnsNull()
    {
        // Arrange
        var command = new LoginCommand { UserNameOrEmail = "test@example.com", Password = "WrongPassword!" };

        _userRepositoryMock
            .Setup(r => r.CheckLoginCredentialsAsync(It.IsAny<EmailAddress>(), command.Password, It.IsAny<CancellationToken>()))
            .ReturnsAsync((IUser?)null);

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.Null(result);
        _tokenServiceMock.Verify(t => t.GenerateJwtToken(It.IsAny<IUser>()), Times.Never);
    }

    [Fact]
    public async Task Handle_WithInvalidUserName_ReturnsNull()
    {
        // Arrange - "ab" is too short for UserName (min 3 chars), should return null
        var command = new LoginCommand { UserNameOrEmail = "ab", Password = "Password123!" };

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.Null(result);
    }

    [Fact]
    public async Task Handle_StoresRefreshTokenWithCorrectExpiration()
    {
        // Arrange
        var user = CreateMockUser();
        var command = new LoginCommand { UserNameOrEmail = "test@example.com", Password = "Password123!" };

        _userRepositoryMock
            .Setup(r => r.CheckLoginCredentialsAsync(It.IsAny<EmailAddress>(), command.Password, It.IsAny<CancellationToken>()))
            .ReturnsAsync(user.Object);

        _tokenServiceMock.Setup(t => t.GenerateJwtToken(It.IsAny<IUser>())).Returns("jwt-token");
        _tokenServiceMock.Setup(t => t.GenerateRefreshToken()).Returns("refresh-token");

        var beforeCall = DateTime.UtcNow;

        // Act
        await _handler.Handle(command, CancellationToken.None);

        var afterCall = DateTime.UtcNow;

        // Assert
        _userRepositoryMock.Verify(
            r => r.StoreRefreshTokenAsync(
                "refresh-token",
                It.Is<DateTime>(d =>
                    d >= beforeCall.AddDays(_jwtSettings.RefreshTokenExpirationInDays).AddSeconds(-1) &&
                    d <= afterCall.AddDays(_jwtSettings.RefreshTokenExpirationInDays).AddSeconds(1)),
                It.IsAny<UserId>(),
                It.IsAny<CancellationToken>()),
            Times.Once);
    }

    private static Mock<IUser> CreateMockUser()
    {
        var mockUser = new Mock<IUser>();
        var userId = new UserId(Guid.NewGuid());
        var userName = new UserName("testuser");
        var email = new EmailAddress("test@example.com");
        var phoneNumber = new PhoneNumber("+14155552671");
        var contactInfo = new ContactInfo(userName, phoneNumber, email);

        mockUser.Setup(u => u.Id).Returns(userId);
        mockUser.Setup(u => u.ContactInfo).Returns(contactInfo);

        return mockUser;
    }
}
