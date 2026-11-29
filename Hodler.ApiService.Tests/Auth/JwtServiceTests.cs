using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Hodler.Application.Auth;
using Microsoft.Extensions.Internal;
using Microsoft.Extensions.Options;

namespace Hodler.ApiService.Tests.Auth;

public class JwtServiceTests
{
    private const string SecretKey = "super-secret-key-that-is-long-enough-for-hmac-256-algorithm";

    private readonly DateTimeOffset _frozenTime = new(2025, 1, 1, 12, 0, 0, TimeSpan.Zero);

    private readonly JwtSettings _settings = new()
    {
        Issuer = "test-issuer",
        Audience = "test-audience",
        SecretKey = SecretKey,
        AccessTokenExpiryMinutes = 15,
        RefreshTokenExpiryDays = 7,
        TwoFactorChallengeExpiryMinutes = 5
    };

    private JwtService CreateSut(DateTimeOffset? utcNow = null)
    {
        var clock = new Mock<ISystemClock>();
        clock.SetupGet(c => c.UtcNow).Returns(utcNow ?? _frozenTime);
        return new JwtService(Options.Create(_settings), clock.Object);
    }

    [Fact]
    public void GenerateAccessToken_ReturnsValidJwt_WithExpectedClaims()
    {
        // Arrange
        var sut = CreateSut();
        var userId = Guid.NewGuid().ToString();
        const string email = "user@example.com";
        var roles = new[]
        {
            "Admin"
        };

        // Act
        var (token, expiry) = sut.GenerateAccessToken(userId, email, roles);

        // Assert
        Assert.NotEmpty(token);
        var handler = new JwtSecurityTokenHandler();
        var jwt = handler.ReadJwtToken(token);

        Assert.Equal(_settings.Issuer, jwt.Issuer);
        Assert.Equal(userId, jwt.Subject);
        Assert.Contains(jwt.Claims, c => c.Type == ClaimTypes.Role && c.Value == "Admin");
        Assert.Contains(jwt.Claims, c => c.Type == JwtRegisteredClaimNames.Email && c.Value == email);
    }

    [Fact]
    public void GenerateAccessToken_Expiry_IsAccessTokenExpiryMinutesFromNow()
    {
        // Arrange
        var sut = CreateSut();
        var expectedExpiry = _frozenTime.AddMinutes(_settings.AccessTokenExpiryMinutes);

        // Act
        var (_, expiry) = sut.GenerateAccessToken("uid", "e@e.com", []);

        // Assert
        Assert.Equal(expectedExpiry, expiry);
    }

    [Fact]
    public void GenerateRefreshToken_ReturnsDifferentTokensOnEachCall()
    {
        // Arrange
        var sut = CreateSut();

        // Act
        var (token1, _) = sut.GenerateRefreshToken();
        var (token2, _) = sut.GenerateRefreshToken();

        // Assert
        Assert.NotEqual(token1, token2);
    }

    [Fact]
    public void GenerateRefreshToken_Expiry_IsRefreshTokenExpiryDaysFromNow()
    {
        // Arrange
        var sut = CreateSut();
        var expectedExpiry = _frozenTime.AddDays(_settings.RefreshTokenExpiryDays);

        // Act
        var (_, expiry) = sut.GenerateRefreshToken();

        // Assert
        Assert.Equal(expectedExpiry, expiry);
    }

    [Fact]
    public void ValidateAccessToken_WithValidToken_ReturnsPrincipal()
    {
        // Arrange
        var sut = CreateSut();
        var userId = Guid.NewGuid().ToString();
        var (token, _) = sut.GenerateAccessToken(userId, "test@test.com", []);

        // Act
        var principal = sut.ValidateAccessToken(token);

        // Assert
        Assert.NotNull(principal);
        Assert.Equal(userId, principal.FindFirst(JwtRegisteredClaimNames.Sub)?.Value);
    }

    [Fact]
    public void ValidateAccessToken_WithExpiredToken_StillReturnsPrincipal()
    {
        // Arrange — generate at time T, then validate after expiry
        var pastTime = _frozenTime.AddHours(-1);
        var sut = CreateSut(pastTime);
        var (token, _) = sut.GenerateAccessToken("uid", "e@e.com", []);

        // Act — validation should succeed even for expired tokens (refresh flow)
        var principal = sut.ValidateAccessToken(token);

        // Assert
        Assert.NotNull(principal);
    }

    [Fact]
    public void ValidateAccessToken_WithGarbageToken_ReturnsNull()
    {
        // Arrange
        var sut = CreateSut();

        // Act
        var principal = sut.ValidateAccessToken("not.a.jwt");

        // Assert
        Assert.Null(principal);
    }

    [Fact]
    public void ValidateAccessToken_WithEmptyString_ReturnsNull()
    {
        // Arrange
        var sut = CreateSut();

        // Act
        var principal = sut.ValidateAccessToken(string.Empty);

        // Assert
        Assert.Null(principal);
    }

    [Fact]
    public void GenerateTwoFactorChallengeToken_UsesSeparateAudienceAndPurpose()
    {
        // Arrange
        var sut = CreateSut();
        var userId = Guid.NewGuid().ToString();

        // Act
        var (token, expiry) = sut.GenerateTwoFactorChallengeToken(userId);

        // Assert
        Assert.NotEmpty(token);
        Assert.Equal(
            _frozenTime.AddMinutes(_settings.TwoFactorChallengeExpiryMinutes),
            expiry
        );

        var jwt = new JwtSecurityTokenHandler().ReadJwtToken(token);
        Assert.Equal(userId, jwt.Subject);
        Assert.Contains(_settings.Audience + ":2fa", jwt.Audiences);
        Assert.DoesNotContain(_settings.Audience, jwt.Audiences);
        Assert.Contains(jwt.Claims, c => c.Type == "purpose" && c.Value == "2fa");
    }

    [Fact]
    public void ValidateTwoFactorChallengeToken_WithValidToken_ReturnsPrincipal()
    {
        // Arrange
        var sut = CreateSut(DateTimeOffset.UtcNow);
        var userId = Guid.NewGuid().ToString();
        var (token, _) = sut.GenerateTwoFactorChallengeToken(userId);

        // Act
        var principal = sut.ValidateTwoFactorChallengeToken(token);

        // Assert
        Assert.NotNull(principal);
        Assert.Equal(userId, principal.FindFirst(JwtRegisteredClaimNames.Sub)?.Value);
    }

    [Fact]
    public void ValidateTwoFactorChallengeToken_RejectsAccessToken()
    {
        // Arrange
        var sut = CreateSut();
        var (accessToken, _) = sut.GenerateAccessToken("uid", "e@e.com", []);

        // Act
        var principal = sut.ValidateTwoFactorChallengeToken(accessToken);

        // Assert
        Assert.Null(principal);
    }

    [Fact]
    public void ValidateAccessToken_RejectsTwoFactorChallengeToken()
    {
        // Arrange
        var sut = CreateSut();
        var (challengeToken, _) = sut.GenerateTwoFactorChallengeToken("uid");

        // Act
        var principal = sut.ValidateAccessToken(challengeToken);

        // Assert
        Assert.Null(principal);
    }

    [Fact]
    public void ValidateTwoFactorChallengeToken_WithExpiredToken_ReturnsNull()
    {
        // Arrange
        var sut = CreateSut(DateTimeOffset.UtcNow.AddMinutes(-10));
        var (token, _) = sut.GenerateTwoFactorChallengeToken("uid");

        // Act
        var principal = sut.ValidateTwoFactorChallengeToken(token);

        // Assert
        Assert.Null(principal);
    }
}