using Hodler.Application.Users.Commands;
using Hodler.Application.Users.Services;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;

namespace Hodler.ApiService.Tests.Users.Services;

public class AuthTokenIssuerTests
{
    private readonly Mock<IUserAuthRepository> _repoMock = new();
    private readonly Mock<IJwtTokenService> _jwtMock = new();

    private AuthTokenIssuer CreateSut() => new(_repoMock.Object, _jwtMock.Object);

    private static AuthUserData MakeUser(string id = "user-1", string email = "u@example.com") =>
        new(id, email, null, null, null);

    [Fact]
    public async Task IssueTokensAsync_ReturnsAuthTokens_WithExpectedValues()
    {
        // Arrange
        var user = MakeUser();
        var roles = new[] { "User" };
        var accessExpiry = DateTimeOffset.UtcNow.AddMinutes(15);
        var refreshExpiry = DateTimeOffset.UtcNow.AddDays(7);

        _repoMock
            .Setup(r => r.GetRolesAsync(user.Id, It.IsAny<CancellationToken>()))
            .ReturnsAsync(roles);

        _jwtMock
            .Setup(j => j.GenerateAccessToken(user.Id, user.Email, roles))
            .Returns(("access-token", accessExpiry));

        _jwtMock
            .Setup(j => j.GenerateRefreshToken())
            .Returns(("raw-refresh-token", refreshExpiry));

        _repoMock
            .Setup(r => r.UpdateRefreshTokenAsync(
                user.Id,
                It.IsAny<string>(),
                refreshExpiry,
                It.IsAny<CancellationToken>()))
            .Returns(Task.CompletedTask);

        var sut = CreateSut();

        // Act
        var result = await sut.IssueTokensAsync(user);

        // Assert
        Assert.Equal("access-token", result.AccessToken);
        Assert.Equal(accessExpiry, result.AccessTokenExpiry);
        Assert.Equal("raw-refresh-token", result.RefreshToken);
        Assert.Equal(refreshExpiry, result.RefreshTokenExpiry);
    }

    [Fact]
    public async Task IssueTokensAsync_StoresHashedRefreshToken_NotRawToken()
    {
        // Arrange
        var user = MakeUser();
        var rawRefresh = "raw-refresh-token";
        var expectedHash = AuthTokenHelper.HashToken(rawRefresh);

        _repoMock.Setup(r => r.GetRolesAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync([]);
        _jwtMock.Setup(j => j.GenerateAccessToken(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<IEnumerable<string>>()))
            .Returns(("tok", DateTimeOffset.UtcNow));
        _jwtMock.Setup(j => j.GenerateRefreshToken())
            .Returns((rawRefresh, DateTimeOffset.UtcNow.AddDays(7)));

        string? capturedHash = null;
        _repoMock
            .Setup(r => r.UpdateRefreshTokenAsync(
                It.IsAny<string>(),
                It.IsAny<string?>(),
                It.IsAny<DateTimeOffset?>(),
                It.IsAny<CancellationToken>()))
            .Callback<string, string?, DateTimeOffset?, CancellationToken>(
                (_, hash, _, _) => capturedHash = hash)
            .Returns(Task.CompletedTask);

        var sut = CreateSut();

        // Act
        await sut.IssueTokensAsync(user);

        // Assert
        Assert.Equal(expectedHash, capturedHash);
        Assert.NotEqual(rawRefresh, capturedHash);
    }

    [Fact]
    public async Task IssueTokensAsync_CallsGetRolesWithCorrectUserId()
    {
        // Arrange
        var user = MakeUser("specific-user-id");

        _repoMock.Setup(r => r.GetRolesAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync([]);
        _jwtMock.Setup(j => j.GenerateAccessToken(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<IEnumerable<string>>()))
            .Returns(("tok", DateTimeOffset.UtcNow));
        _jwtMock.Setup(j => j.GenerateRefreshToken())
            .Returns(("ref", DateTimeOffset.UtcNow.AddDays(7)));
        _repoMock.Setup(r => r.UpdateRefreshTokenAsync(
            It.IsAny<string>(), It.IsAny<string?>(), It.IsAny<DateTimeOffset?>(), It.IsAny<CancellationToken>()))
            .Returns(Task.CompletedTask);

        var sut = CreateSut();

        // Act
        await sut.IssueTokensAsync(user);

        // Assert
        _repoMock.Verify(r => r.GetRolesAsync("specific-user-id", It.IsAny<CancellationToken>()), Times.Once);
    }
}
