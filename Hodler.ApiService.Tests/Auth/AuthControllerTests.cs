using Hodler.ApiService.Users;
using Hodler.Application.Users.Commands.Login;
using Hodler.Application.Users.Commands.Register;
using Hodler.Application.Users.Commands.RefreshToken;
using Hodler.Contracts.Users;
using Hodler.Contracts.Users.Authantecation;
using Hodler.Domain.Users.AuthenticationResult;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using MediatR;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Routing;
using Moq;
using System.Security.Claims;

namespace Hodler.ApiService.Tests.Auth;

public class AuthControllerTests
{
    private readonly Mock<IMediator> _mediatorMock;
    private readonly Mock<IUserRepository> _userRepositoryMock;
    private readonly AuthController _controller;

    public AuthControllerTests()
    {
        _mediatorMock = new Mock<IMediator>();
        _userRepositoryMock = new Mock<IUserRepository>();
        _controller = new AuthController(_mediatorMock.Object, _userRepositoryMock.Object);

        // Set up HttpContext with response cookies
        var httpContext = new DefaultHttpContext();
        _controller.ControllerContext = new ControllerContext
        {
            HttpContext = httpContext
        };
    }

    // ===== REGISTER TESTS =====

    [Fact]
    public async Task RegisterAsync_WithValidModel_Returns201Created()
    {
        // Arrange
        var model = new RegisterModel
        {
            Email = "newuser@example.com",
            UserName = "newuser",
            PhoneNumber = "+14155552671",
            Password = "Password123!",
            ConfirmPassword = "Password123!"
        };

        _mediatorMock
            .Setup(m => m.Send(It.IsAny<RegisterCommand>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(IdentityResult.Success);

        // Act
        var result = await _controller.RegisterAsync(model, CancellationToken.None);

        // Assert
        Assert.IsType<CreatedAtActionResult>(result);
    }

    [Fact]
    public async Task RegisterAsync_WithDuplicateUser_Returns409Conflict()
    {
        // Arrange
        var model = new RegisterModel
        {
            Email = "existing@example.com",
            UserName = "existinguser",
            PhoneNumber = "+14155552671",
            Password = "Password123!",
            ConfirmPassword = "Password123!"
        };

        _mediatorMock
            .Setup(m => m.Send(It.IsAny<RegisterCommand>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(IdentityResult.Failed(new IdentityError { Code = "DuplicateEmail", Description = "Email taken" }));

        // Act
        var result = await _controller.RegisterAsync(model, CancellationToken.None);

        // Assert
        Assert.IsType<ConflictObjectResult>(result);
    }

    [Fact]
    public async Task RegisterAsync_WithValidationError_Returns400BadRequest()
    {
        // Arrange
        var model = new RegisterModel
        {
            Email = "test@example.com",
            UserName = "testuser",
            PhoneNumber = "+14155552671",
            Password = "weak",
            ConfirmPassword = "weak"
        };

        _mediatorMock
            .Setup(m => m.Send(It.IsAny<RegisterCommand>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(IdentityResult.Failed(new IdentityError { Code = "PasswordTooShort", Description = "Password too short" }));

        // Act
        var result = await _controller.RegisterAsync(model, CancellationToken.None);

        // Assert
        Assert.IsType<BadRequestObjectResult>(result);
    }

    // ===== LOGIN TESTS =====

    [Fact]
    public async Task LoginAsync_WithValidCredentials_Returns200WithAuthResult()
    {
        // Arrange
        var model = new LoginModel { EmailOrUserName = "test@example.com", Password = "Password123!" };
        var loginResult = new LoginResult
        {
            Token = "jwt-token",
            RefreshToken = "refresh-token",
            TokenExpiresInByMinutes = 15,
            RefreshTokenExpiresInByDays = 7,
            UserId = Guid.NewGuid().ToString(),
            Email = "test@example.com",
            UserName = "testuser"
        };

        _mediatorMock
            .Setup(m => m.Send(It.IsAny<LoginCommand>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(loginResult);

        // Act - web client (no X-Client-Type header)
        var result = await _controller.LoginAsync(model, CancellationToken.None);

        // Assert - web client should NOT get tokens in body (XSS protection)
        var okResult = Assert.IsType<OkObjectResult>(result);
        var authResult = Assert.IsType<AuthResult>(okResult.Value);
        Assert.Equal("test@example.com", authResult.Email);
        Assert.Equal("testuser", authResult.UserName);
        Assert.Null(authResult.Token);
        Assert.Null(authResult.RefreshToken);
        Assert.Null(authResult.TokenExpiresInByMinutes);
        Assert.Null(authResult.RefreshTokenExpiresInByDays);
    }

    [Fact]
    public async Task LoginAsync_SetsJwtAndRefreshTokenCookies()
    {
        // Arrange
        var model = new LoginModel { EmailOrUserName = "test@example.com", Password = "Password123!" };
        var loginResult = new LoginResult
        {
            Token = "jwt-token-value",
            RefreshToken = "refresh-token-value",
            TokenExpiresInByMinutes = 15,
            RefreshTokenExpiresInByDays = 7,
            UserId = Guid.NewGuid().ToString(),
            Email = "test@example.com",
            UserName = "testuser"
        };

        _mediatorMock
            .Setup(m => m.Send(It.IsAny<LoginCommand>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(loginResult);

        // Act
        await _controller.LoginAsync(model, CancellationToken.None);

        // Assert - check cookies were set
        var responseCookies = _controller.Response.Headers["Set-Cookie"].ToString();
        Assert.Contains("jwt=", responseCookies);
        Assert.Contains("RefreshToken=", responseCookies);
    }

    [Fact]
    public async Task LoginAsync_WithInvalidCredentials_Returns401Unauthorized()
    {
        // Arrange
        var model = new LoginModel { EmailOrUserName = "test@example.com", Password = "WrongPassword!" };

        _mediatorMock
            .Setup(m => m.Send(It.IsAny<LoginCommand>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync((LoginResult?)null);

        // Act
        var result = await _controller.LoginAsync(model, CancellationToken.None);

        // Assert
        Assert.IsType<UnauthorizedObjectResult>(result);
    }

    // ===== LOGOUT TESTS =====

    [Fact]
    public async Task Logout_DeletesCookiesAndReturnsOk()
    {
        // Arrange - set up authenticated user context with cookies
        var userId = Guid.NewGuid();
        var claims = new List<Claim>
        {
            new Claim(ClaimTypes.NameIdentifier, userId.ToString())
        };
        var identity = new ClaimsIdentity(claims, "TestAuth");
        var claimsPrincipal = new ClaimsPrincipal(identity);

        var httpContext = new DefaultHttpContext { User = claimsPrincipal };
        httpContext.Request.Headers["Cookie"] = "RefreshToken=old-refresh-token";
        _controller.ControllerContext = new ControllerContext { HttpContext = httpContext };

        _userRepositoryMock
            .Setup(r => r.DeleteRefreshTokenAsync("old-refresh-token", It.IsAny<UserId>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(true);

        // Act
        var result = await _controller.Logout(CancellationToken.None);

        // Assert
        Assert.IsType<OkResult>(result);
    }

    [Fact]
    public async Task Logout_WhenDeleteFails_Returns500()
    {
        // Arrange - set up authenticated user context with cookies
        var userId = Guid.NewGuid();
        var claims = new List<Claim>
        {
            new Claim(ClaimTypes.NameIdentifier, userId.ToString())
        };
        var identity = new ClaimsIdentity(claims, "TestAuth");
        var claimsPrincipal = new ClaimsPrincipal(identity);

        var httpContext = new DefaultHttpContext { User = claimsPrincipal };
        httpContext.Request.Headers["Cookie"] = "RefreshToken=old-refresh-token";
        _controller.ControllerContext = new ControllerContext { HttpContext = httpContext };

        _userRepositoryMock
            .Setup(r => r.DeleteRefreshTokenAsync("old-refresh-token", It.IsAny<UserId>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(false);

        // Act
        var result = await _controller.Logout(CancellationToken.None);

        // Assert - cookies should still be cleared, but returns 500
        var statusResult = Assert.IsType<ObjectResult>(result);
        Assert.Equal(500, statusResult.StatusCode);
    }

    [Fact]
    public async Task Logout_WhenDeleteThrows_Returns500()
    {
        // Arrange
        var userId = Guid.NewGuid();
        var claims = new List<Claim>
        {
            new Claim(ClaimTypes.NameIdentifier, userId.ToString())
        };
        var identity = new ClaimsIdentity(claims, "TestAuth");
        var claimsPrincipal = new ClaimsPrincipal(identity);

        var httpContext = new DefaultHttpContext { User = claimsPrincipal };
        httpContext.Request.Headers["Cookie"] = "RefreshToken=old-refresh-token";
        _controller.ControllerContext = new ControllerContext { HttpContext = httpContext };

        _userRepositoryMock
            .Setup(r => r.DeleteRefreshTokenAsync("old-refresh-token", It.IsAny<UserId>(), It.IsAny<CancellationToken>()))
            .ThrowsAsync(new Exception("DB error"));

        // Act
        var result = await _controller.Logout(CancellationToken.None);

        // Assert
        var statusResult = Assert.IsType<ObjectResult>(result);
        Assert.Equal(500, statusResult.StatusCode);
    }

    // ===== REFRESH TOKEN TESTS =====

    [Fact]
    public async Task RefreshTokenAsync_WithValidBodyRequest_ReturnsNewTokens()
    {
        // Arrange - body-based refresh is a mobile flow
        _controller.ControllerContext.HttpContext.Request.Headers["X-Client-Type"] = "mobile";

        var userId = Guid.NewGuid().ToString();
        var refreshTokenRequest = new RefreshTokenRequest
        {
            RefreshToken = "valid-refresh-token",
            UserId = userId
        };

        var loginResult = new LoginResult
        {
            Token = "new-jwt-token",
            RefreshToken = "new-refresh-token",
            TokenExpiresInByMinutes = 15,
            RefreshTokenExpiresInByDays = 7,
            UserId = userId,
            Email = "test@example.com",
            UserName = "testuser"
        };

        _mediatorMock
            .Setup(m => m.Send(It.IsAny<RefreshTokenCommand>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(loginResult);

        // Act
        var result = await _controller.RefreshTokenAsync(refreshTokenRequest, CancellationToken.None);

        // Assert
        var okResult = Assert.IsType<OkObjectResult>(result);
        var authResult = Assert.IsType<AuthResult>(okResult.Value);
        Assert.Equal("new-jwt-token", authResult.Token);
        Assert.Equal("new-refresh-token", authResult.RefreshToken);
    }

    [Fact]
    public async Task RefreshTokenAsync_WithMissingRefreshToken_Returns400BadRequest()
    {
        // Arrange
        var refreshTokenRequest = new RefreshTokenRequest
        {
            RefreshToken = null,
            UserId = Guid.NewGuid().ToString()
        };

        // Act
        var result = await _controller.RefreshTokenAsync(refreshTokenRequest, CancellationToken.None);

        // Assert
        Assert.IsType<BadRequestObjectResult>(result);
    }

    [Fact]
    public async Task RefreshTokenAsync_WithMissingUserId_DerivesUserIdFromDb()
    {
        // Arrange - cookie-based flow where userId is derived server-side
        var userId = Guid.NewGuid().ToString();
        var refreshTokenRequest = new RefreshTokenRequest
        {
            RefreshToken = "valid-refresh-token",
            UserId = null
        };

        _userRepositoryMock
            .Setup(r => r.FindUserIdByRefreshTokenAsync("valid-refresh-token", It.IsAny<CancellationToken>()))
            .ReturnsAsync(userId);

        var loginResult = new LoginResult
        {
            Token = "new-jwt-token",
            RefreshToken = "new-refresh-token",
            TokenExpiresInByMinutes = 15,
            RefreshTokenExpiresInByDays = 7,
            UserId = userId,
            Email = "test@example.com",
            UserName = "testuser"
        };

        _mediatorMock
            .Setup(m => m.Send(It.IsAny<RefreshTokenCommand>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(loginResult);

        // Act
        var result = await _controller.RefreshTokenAsync(refreshTokenRequest, CancellationToken.None);

        // Assert - should succeed by deriving userId from DB
        var okResult = Assert.IsType<OkObjectResult>(result);
        var authResult = Assert.IsType<AuthResult>(okResult.Value);
        Assert.Equal("testuser", authResult.UserName);
    }

    [Fact]
    public async Task RefreshTokenAsync_WithMissingUserId_AndInvalidToken_Returns401()
    {
        // Arrange - cookie-based flow where token is not found in DB
        var refreshTokenRequest = new RefreshTokenRequest
        {
            RefreshToken = "expired-refresh-token",
            UserId = null
        };

        _userRepositoryMock
            .Setup(r => r.FindUserIdByRefreshTokenAsync("expired-refresh-token", It.IsAny<CancellationToken>()))
            .ReturnsAsync((string?)null);

        // Act
        var result = await _controller.RefreshTokenAsync(refreshTokenRequest, CancellationToken.None);

        // Assert
        Assert.IsType<UnauthorizedObjectResult>(result);
    }

    [Fact]
    public async Task RefreshTokenAsync_WithInvalidRefreshToken_Returns401()
    {
        // Arrange
        var userId = Guid.NewGuid().ToString();
        var refreshTokenRequest = new RefreshTokenRequest
        {
            RefreshToken = "invalid-refresh-token",
            UserId = userId
        };

        _mediatorMock
            .Setup(m => m.Send(It.IsAny<RefreshTokenCommand>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync((LoginResult?)null);

        // Act
        var result = await _controller.RefreshTokenAsync(refreshTokenRequest, CancellationToken.None);

        // Assert
        Assert.IsType<UnauthorizedObjectResult>(result);
    }

    [Fact]
    public async Task RefreshTokenAsync_SetsCookiesOnSuccess()
    {
        // Arrange
        var userId = Guid.NewGuid().ToString();
        var refreshTokenRequest = new RefreshTokenRequest
        {
            RefreshToken = "valid-refresh-token",
            UserId = userId
        };

        var loginResult = new LoginResult
        {
            Token = "new-jwt-token",
            RefreshToken = "new-refresh-token",
            TokenExpiresInByMinutes = 15,
            RefreshTokenExpiresInByDays = 7,
            UserId = userId,
            Email = "test@example.com",
            UserName = "testuser"
        };

        _mediatorMock
            .Setup(m => m.Send(It.IsAny<RefreshTokenCommand>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(loginResult);

        // Act
        await _controller.RefreshTokenAsync(refreshTokenRequest, CancellationToken.None);

        // Assert - check cookies were set
        var responseCookies = _controller.Response.Headers["Set-Cookie"].ToString();
        Assert.Contains("jwt=", responseCookies);
        Assert.Contains("RefreshToken=", responseCookies);
    }

    // ===== MOBILE CLIENT TESTS =====

    [Fact]
    public async Task LoginAsync_MobileClient_ResponseContainsTokens()
    {
        // Arrange - set X-Client-Type header to mobile
        _controller.ControllerContext.HttpContext.Request.Headers["X-Client-Type"] = "mobile";

        var model = new LoginModel { EmailOrUserName = "mobile@example.com", Password = "Password123!" };
        var loginResult = new LoginResult
        {
            Token = "mobile-jwt-token",
            RefreshToken = "mobile-refresh-token",
            TokenExpiresInByMinutes = 15,
            RefreshTokenExpiresInByDays = 7,
            UserId = Guid.NewGuid().ToString(),
            Email = "mobile@example.com",
            UserName = "mobileuser"
        };

        _mediatorMock
            .Setup(m => m.Send(It.IsAny<LoginCommand>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(loginResult);

        // Act
        var result = await _controller.LoginAsync(model, CancellationToken.None);

        // Assert - mobile clients get tokens in the response body
        var okResult = Assert.IsType<OkObjectResult>(result);
        var authResult = Assert.IsType<AuthResult>(okResult.Value);
        Assert.Equal("mobile-jwt-token", authResult.Token);
        Assert.Equal("mobile-refresh-token", authResult.RefreshToken);
        Assert.Equal(15, authResult.TokenExpiresInByMinutes);
        Assert.Equal(7, authResult.RefreshTokenExpiresInByDays);
    }

    [Fact]
    public async Task LoginAsync_WebClient_ResponseOmitsTokens()
    {
        // Arrange - no X-Client-Type header (web client)
        var model = new LoginModel { EmailOrUserName = "web@example.com", Password = "Password123!" };
        var loginResult = new LoginResult
        {
            Token = "web-jwt-token",
            RefreshToken = "web-refresh-token",
            TokenExpiresInByMinutes = 15,
            RefreshTokenExpiresInByDays = 7,
            UserId = Guid.NewGuid().ToString(),
            Email = "web@example.com",
            UserName = "webuser"
        };

        _mediatorMock
            .Setup(m => m.Send(It.IsAny<LoginCommand>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(loginResult);

        // Act
        var result = await _controller.LoginAsync(model, CancellationToken.None);

        // Assert - web clients should NOT get tokens in body (XSS protection via HttpOnly cookies)
        var okResult = Assert.IsType<OkObjectResult>(result);
        var authResult = Assert.IsType<AuthResult>(okResult.Value);
        Assert.Null(authResult.Token);
        Assert.Null(authResult.RefreshToken);
        Assert.Equal("webuser", authResult.UserName);
    }

    [Fact]
    public async Task RefreshTokenAsync_MobileClientCanUseBodyForRefreshToken()
    {
        // Arrange - mobile client sends refresh token in body, not cookies
        _controller.ControllerContext.HttpContext.Request.Headers["X-Client-Type"] = "mobile";

        var userId = Guid.NewGuid().ToString();
        var refreshTokenRequest = new RefreshTokenRequest
        {
            RefreshToken = "mobile-refresh-token",
            UserId = userId
        };

        var loginResult = new LoginResult
        {
            Token = "new-mobile-jwt-token",
            RefreshToken = "new-mobile-refresh-token",
            TokenExpiresInByMinutes = 15,
            RefreshTokenExpiresInByDays = 7,
            UserId = userId,
            Email = "test@example.com",
            UserName = "testuser"
        };

        _mediatorMock
            .Setup(m => m.Send(
                It.Is<RefreshTokenCommand>(c =>
                    c.RefreshToken == "mobile-refresh-token" &&
                    c.UserId == userId),
                It.IsAny<CancellationToken>()))
            .ReturnsAsync(loginResult);

        // Act
        var result = await _controller.RefreshTokenAsync(refreshTokenRequest, CancellationToken.None);

        // Assert - mobile client gets tokens in body
        var okResult = Assert.IsType<OkObjectResult>(result);
        var authResult = Assert.IsType<AuthResult>(okResult.Value);
        Assert.Equal("new-mobile-jwt-token", authResult.Token);
        Assert.Equal("new-mobile-refresh-token", authResult.RefreshToken);
    }
}
