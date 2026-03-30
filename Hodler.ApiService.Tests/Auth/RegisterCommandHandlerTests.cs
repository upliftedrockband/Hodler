using Hodler.Application.Users.Commands.Register;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Hodler.Domain.Users.ValueObjects;
using Microsoft.AspNetCore.Identity;
using Moq;

namespace Hodler.ApiService.Tests.Auth;

public class RegisterCommandHandlerTests
{
    private readonly Mock<IUserRepository> _userRepositoryMock;
    private readonly RegisterCommandHandler _handler;

    public RegisterCommandHandlerTests()
    {
        _userRepositoryMock = new Mock<IUserRepository>();
        _handler = new RegisterCommandHandler(_userRepositoryMock.Object);
    }

    [Fact]
    public async Task Handle_WithValidInput_ReturnsSucceededIdentityResult()
    {
        // Arrange
        var command = new RegisterCommand
        {
            Email = "newuser@example.com",
            UserName = "newuser",
            PhoneNumber = "+14155552671",
            Password = "Password123!"
        };

        _userRepositoryMock
            .Setup(r => r.CreateAsync(It.IsAny<IUser>(), command.Password, It.IsAny<CancellationToken>()))
            .ReturnsAsync(IdentityResult.Success);

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.True(result.Succeeded);
        _userRepositoryMock.Verify(
            r => r.CreateAsync(It.IsAny<IUser>(), "Password123!", It.IsAny<CancellationToken>()),
            Times.Once);
    }

    [Fact]
    public async Task Handle_WithDuplicateUser_ReturnsDuplicateError()
    {
        // Arrange
        var command = new RegisterCommand
        {
            Email = "existing@example.com",
            UserName = "existinguser",
            PhoneNumber = "+14155552671",
            Password = "Password123!"
        };

        _userRepositoryMock
            .Setup(r => r.CreateAsync(It.IsAny<IUser>(), command.Password, It.IsAny<CancellationToken>()))
            .ReturnsAsync(IdentityResult.Failed(new IdentityError { Code = "DuplicateEmail", Description = "Email already taken" }));

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.False(result.Succeeded);
        Assert.Contains(result.Errors, e => e.Code == "DuplicateEmail");
    }

    [Fact]
    public async Task Handle_WithInvalidEmail_ReturnsFailedWithErrorDetails()
    {
        // Arrange
        var command = new RegisterCommand
        {
            Email = "not-an-email",
            UserName = "newuser",
            PhoneNumber = "+14155552671",
            Password = "Password123!"
        };

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.False(result.Succeeded);
        Assert.Contains(result.Errors, e => e.Code == "ValidationError");
        Assert.NotEmpty(result.Errors.First().Description);
    }

    [Fact]
    public async Task Handle_WithInvalidUserName_ReturnsFailedWithErrorDetails()
    {
        // Arrange - UserName must be 3-30 characters
        var command = new RegisterCommand
        {
            Email = "valid@example.com",
            UserName = "ab", // Too short
            PhoneNumber = "+14155552671",
            Password = "Password123!"
        };

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.False(result.Succeeded);
        Assert.Contains(result.Errors, e => e.Code == "ValidationError");
    }

    [Fact]
    public async Task Handle_WithInvalidPhoneNumber_ReturnsFailedWithErrorDetails()
    {
        // Arrange
        var command = new RegisterCommand
        {
            Email = "valid@example.com",
            UserName = "validuser",
            PhoneNumber = "123", // Too short, invalid format
            Password = "Password123!"
        };

        // Act
        var result = await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.False(result.Succeeded);
        Assert.Contains(result.Errors, e => e.Code == "ValidationError");
    }

    [Fact]
    public async Task Handle_CreatesUserWithCorrectContactInfo()
    {
        // Arrange
        var command = new RegisterCommand
        {
            Email = "test@example.com",
            UserName = "testuser",
            PhoneNumber = "+14155552671",
            Password = "Password123!"
        };

        IUser? capturedUser = null;
        _userRepositoryMock
            .Setup(r => r.CreateAsync(It.IsAny<IUser>(), command.Password, It.IsAny<CancellationToken>()))
            .Callback<IUser, string, CancellationToken>((user, _, _) => capturedUser = user)
            .ReturnsAsync(IdentityResult.Success);

        // Act
        await _handler.Handle(command, CancellationToken.None);

        // Assert
        Assert.NotNull(capturedUser);
        Assert.Equal("test@example.com", capturedUser.ContactInfo.Email.Value);
        Assert.Equal("testuser", capturedUser.ContactInfo.UserName.Value);
        Assert.Equal("+14155552671", capturedUser.ContactInfo.PhoneNumber.Value);
        Assert.NotEqual(Guid.Empty, capturedUser.Id.Value);
    }

    [Fact]
    public async Task Handle_WithUnexpectedException_Propagates()
    {
        // Arrange
        var command = new RegisterCommand
        {
            Email = "test@example.com",
            UserName = "testuser",
            PhoneNumber = "+14155552671",
            Password = "Password123!"
        };

        _userRepositoryMock
            .Setup(r => r.CreateAsync(It.IsAny<IUser>(), command.Password, It.IsAny<CancellationToken>()))
            .ThrowsAsync(new InvalidOperationException("Database connection failed"));

        // Act & Assert - unexpected exceptions should propagate, not be swallowed
        await Assert.ThrowsAsync<InvalidOperationException>(
            () => _handler.Handle(command, CancellationToken.None));
    }
}
