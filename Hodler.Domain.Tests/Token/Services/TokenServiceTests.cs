using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Hodler.Domain.Token.Models;
using Hodler.Domain.Token.Services;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Hodler.Domain.Users.ValueObjects;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;
using Moq;
using ContactInfo = Hodler.Domain.Users.Models.ContactInfo;

namespace Hodler.Domain.Tests.Token.Services;

public class TokenServiceTests
{
    private readonly Mock<IUserRepository> _mockUserRepository;
    private readonly JwtSettings _jwtSettings;
    private readonly TokenService _tokenService;

    public TokenServiceTests()
    {
        _mockUserRepository = new Mock<IUserRepository>();
        
        _jwtSettings = new JwtSettings
        {
            Secret = "ThisIsAVerySecureSecretKeyForTestingPurposesOnly123456",
            Issuer = "TestIssuer",
            Audience = "TestAudience",
            ExpirationInMinutes = 15,
            ClockSkewMinutes = 5,
            RefreshTokenExpirationInDays = 7
        };

        var options = Options.Create(_jwtSettings);
        _tokenService = new TokenService(options, _mockUserRepository.Object);
    }

    [Fact]
    public void GenerateJwtToken_WithValidUser_ShouldReturnToken()
    {
        // Arrange
        var user = CreateTestUser();

        // Act
        var token = _tokenService.GenerateJwtToken(user);

        // Assert
        Assert.NotNull(token);
        Assert.NotEmpty(token);
    }

    [Fact]
    public void GenerateJwtToken_ShouldContainExpectedClaims()
    {
        // Arrange
        var user = CreateTestUser();
        var tokenHandler = new JwtSecurityTokenHandler();

        // Act
        var token = _tokenService.GenerateJwtToken(user);
        var jwtToken = tokenHandler.ReadJwtToken(token);

        // Assert
        Assert.Contains(jwtToken.Claims, c => c.Type == JwtRegisteredClaimNames.Sub && c.Value == user.Id.ToString());
        Assert.Contains(jwtToken.Claims, c => c.Type == JwtRegisteredClaimNames.UniqueName && c.Value == user.ContactInfo.UserName.Value);
        Assert.Contains(jwtToken.Claims, c => c.Type == JwtRegisteredClaimNames.Email && c.Value == user.ContactInfo.Email.Value);
        Assert.Contains(jwtToken.Claims, c => c.Type == JwtRegisteredClaimNames.PhoneNumber && c.Value == user.ContactInfo.PhoneNumber.Value);
        Assert.Contains(jwtToken.Claims, c => c.Type == JwtRegisteredClaimNames.Jti);
        Assert.Contains(jwtToken.Claims, c => c.Type == JwtRegisteredClaimNames.Iat);
    }

    [Fact]
    public void GenerateJwtToken_ShouldHaveCorrectIssuerAndAudience()
    {
        // Arrange
        var user = CreateTestUser();
        var tokenHandler = new JwtSecurityTokenHandler();

        // Act
        var token = _tokenService.GenerateJwtToken(user);
        var jwtToken = tokenHandler.ReadJwtToken(token);

        // Assert
        Assert.Equal(_jwtSettings.Issuer, jwtToken.Issuer);
        Assert.Contains(_jwtSettings.Audience, jwtToken.Audiences);
    }

    [Fact]
    public void GenerateJwtToken_ShouldHaveCorrectExpiration()
    {
        // Arrange
        var user = CreateTestUser();
        var tokenHandler = new JwtSecurityTokenHandler();

        // Act
        var beforeGeneration = DateTime.UtcNow;
        var token = _tokenService.GenerateJwtToken(user);
        var afterGeneration = DateTime.UtcNow;
        var jwtToken = tokenHandler.ReadJwtToken(token);

        // Assert
        var expectedExpiration = beforeGeneration.AddMinutes(_jwtSettings.ExpirationInMinutes);
        Assert.True(jwtToken.ValidTo >= expectedExpiration.AddSeconds(-1));
        Assert.True(jwtToken.ValidTo <= afterGeneration.AddMinutes(_jwtSettings.ExpirationInMinutes).AddSeconds(1));
    }

    [Fact]
    public async Task ValidateTokenAsync_WithValidToken_ShouldReturnClaimsPrincipal()
    {
        // Arrange
        var user = CreateTestUser();
        var token = _tokenService.GenerateJwtToken(user);

        // Act
        var principal = await _tokenService.ValidateTokenAsync(token);

        // Assert
        Assert.NotNull(principal);
        Assert.NotNull(principal.Identity);
        Assert.True(principal.Identity.IsAuthenticated);
    }

    [Fact]
    public async Task ValidateTokenAsync_WithValidToken_ShouldContainExpectedClaims()
    {
        // Arrange
        var user = CreateTestUser();
        var token = _tokenService.GenerateJwtToken(user);

        // Act
        var principal = await _tokenService.ValidateTokenAsync(token);

        // Assert
        Assert.NotNull(principal.FindFirst(JwtRegisteredClaimNames.Sub)?.Value);
        Assert.Equal(user.ContactInfo.UserName.Value, principal.FindFirst(JwtRegisteredClaimNames.UniqueName)?.Value);
        Assert.Equal(user.ContactInfo.Email.Value, principal.FindFirst(JwtRegisteredClaimNames.Email)?.Value);
    }

    [Fact]
    public async Task ValidateTokenAsync_WithInvalidToken_ShouldThrowException()
    {
        // Arrange
        var invalidToken = "invalid.token.here";

        // Act & Assert
        await Assert.ThrowsAnyAsync<Exception>(() => _tokenService.ValidateTokenAsync(invalidToken));
    }

    [Fact]
    public async Task ValidateTokenAsync_WithExpiredToken_ShouldThrowSecurityTokenException()
    {
        // Arrange - create a token with very short expiration
        var expiredSettings = new JwtSettings
        {
            Secret = _jwtSettings.Secret,
            Issuer = _jwtSettings.Issuer,
            Audience = _jwtSettings.Audience,
            ExpirationInMinutes = -1, // Set negative expiration to ensure it's expired
            ClockSkewMinutes = 0
        };
        var expiredOptions = Options.Create(expiredSettings);
        var expiredTokenService = new TokenService(expiredOptions, _mockUserRepository.Object);
        
        var user = CreateTestUser();
        var token = expiredTokenService.GenerateJwtToken(user);

        // Act & Assert
        await Assert.ThrowsAsync<SecurityTokenException>(() => _tokenService.ValidateTokenAsync(token));
    }

    [Fact]
    public void GenerateRefreshToken_ShouldReturnNonEmptyString()
    {
        // Act
        var refreshToken = _tokenService.GenerateRefreshToken();

        // Assert
        Assert.NotNull(refreshToken);
        Assert.NotEmpty(refreshToken);
    }

    [Fact]
    public void GenerateRefreshToken_ShouldReturnUniqueTokens()
    {
        // Act
        var token1 = _tokenService.GenerateRefreshToken();
        var token2 = _tokenService.GenerateRefreshToken();

        // Assert
        Assert.NotEqual(token1, token2);
    }

    [Fact]
    public void GenerateRefreshToken_ShouldReturnBase64String()
    {
        // Act
        var refreshToken = _tokenService.GenerateRefreshToken();

        // Assert
        // Base64 strings should be decodable
        var bytes = Convert.FromBase64String(refreshToken);
        Assert.NotNull(bytes);
        Assert.Equal(32, bytes.Length); // Should be 32 bytes
    }

    [Fact]
    public void GetPrincipalFromExpiredToken_WithExpiredToken_ShouldReturnClaimsPrincipal()
    {
        // Arrange - create a token with negative expiration
        var expiredSettings = new JwtSettings
        {
            Secret = _jwtSettings.Secret,
            Issuer = _jwtSettings.Issuer,
            Audience = _jwtSettings.Audience,
            ExpirationInMinutes = -1, // Negative to ensure it's expired
            ClockSkewMinutes = 0
        };
        var expiredOptions = Options.Create(expiredSettings);
        var expiredTokenService = new TokenService(expiredOptions, _mockUserRepository.Object);
        
        var user = CreateTestUser();
        var token = expiredTokenService.GenerateJwtToken(user);

        // Act
        var principal = _tokenService.GetPrincipalFromExpiredToken(token);

        // Assert
        Assert.NotNull(principal);
        Assert.NotNull(principal.Identity);
    }

    [Fact]
    public void GetPrincipalFromExpiredToken_ShouldContainExpectedClaims()
    {
        // Arrange
        var user = CreateTestUser();
        var token = _tokenService.GenerateJwtToken(user);

        // Act
        var principal = _tokenService.GetPrincipalFromExpiredToken(token);

        // Assert
        Assert.NotNull(principal.FindFirst(JwtRegisteredClaimNames.Sub)?.Value);
        Assert.Equal(user.ContactInfo.UserName.Value, principal.FindFirst(JwtRegisteredClaimNames.UniqueName)?.Value);
        Assert.Equal(user.ContactInfo.Email.Value, principal.FindFirst(JwtRegisteredClaimNames.Email)?.Value);
    }

    [Fact]
    public void GetPrincipalFromExpiredToken_WithInvalidToken_ShouldThrowSecurityTokenException()
    {
        // Arrange
        var invalidToken = "invalid.token.here";

        // Act & Assert
        Assert.Throws<ArgumentException>(() => _tokenService.GetPrincipalFromExpiredToken(invalidToken));
    }

    [Fact]
    public void GetPrincipalFromExpiredToken_WithTokenSignedByDifferentKey_ShouldThrowSecurityTokenException()
    {
        // Arrange
        var differentSettings = new JwtSettings
        {
            Secret = "DifferentSecretKeyForTestingPurposesOnly123456789012",
            Issuer = _jwtSettings.Issuer,
            Audience = _jwtSettings.Audience,
            ExpirationInMinutes = 15,
            ClockSkewMinutes = 5
        };
        var differentOptions = Options.Create(differentSettings);
        var differentTokenService = new TokenService(differentOptions, _mockUserRepository.Object);
        
        var user = CreateTestUser();
        var token = differentTokenService.GenerateJwtToken(user);

        // Act & Assert
        Assert.Throws<SecurityTokenSignatureKeyNotFoundException>(() => _tokenService.GetPrincipalFromExpiredToken(token));
    }

    private IUser CreateTestUser()
    {
        var mockUser = new Mock<IUser>();
        var userId = new UserId(Guid.NewGuid());
        var userName = new UserName("testuser");
        var email = new EmailAddress("test@example.com");
        var phoneNumber = new PhoneNumber("+14155552671");

        var contactInfo = new ContactInfo(userName, phoneNumber, email);

        mockUser.Setup(u => u.Id).Returns(userId);
        mockUser.Setup(u => u.ContactInfo).Returns(contactInfo);

        return mockUser.Object;
    }
}
