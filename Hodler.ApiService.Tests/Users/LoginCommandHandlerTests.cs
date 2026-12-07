using System.Net.Mail;
using Hodler.Application.Users.Commands.Login;
using Hodler.Application.Users.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Logging.Abstractions;

namespace Hodler.ApiService.Tests.Users;

public class LoginCommandHandlerTests
{
    private readonly Mock<IUserAuthRepository> _repo = new();
    private readonly Mock<IAuthTokenIssuer> _issuer = new();
    private readonly Mock<IJwtTokenService> _jwt = new();
    private readonly Mock<ILoginAttemptLimiter> _limiter = new();

    private static readonly AuthUserData User = new(
        "user-1",
        "user@example.com",
        null,
        null,
        null
    );

    private LoginCommandHandler CreateSut() => new(
        _repo.Object,
        _issuer.Object,
        _jwt.Object,
        _limiter.Object,
        new FakeTransactionService(),
        NullLogger<LoginCommandHandler>.Instance
    );

    private static LoginCommand Command() => new(
        new MailAddress("user@example.com"),
        new UserPassword("Password1!")
    );

    [Fact]
    public async Task Login_WithoutTwoFactor_IssuesTokens()
    {
        _repo
            .Setup(x => x.ValidateCredentialsAsync(
                It.IsAny<string>(),
                It.IsAny<string>(),
                It.IsAny<CancellationToken>()))
            .ReturnsAsync(User);
        _repo
            .Setup(x => x.GetTwoFactorStateAsync(
                User.Id,
                It.IsAny<CancellationToken>()))
            .ReturnsAsync(new TwoFactorState(false, 0));

        var tokens = new AuthTokens(
            "access",
            DateTimeOffset.UtcNow.AddMinutes(15),
            "refresh",
            DateTimeOffset.UtcNow.AddDays(7)
        );
        _issuer
            .Setup(x => x.IssueTokensAsync(User, It.IsAny<CancellationToken>()))
            .ReturnsAsync(tokens);

        var result = await CreateSut().Handle(Command(), CancellationToken.None);

        Assert.False(result.RequiresTwoFactor);
        Assert.Same(tokens, result.Tokens);
        Assert.Null(result.TwoFactorChallengeToken);
        _limiter.Verify(
            x => x.ResetAsync("user@example.com", It.IsAny<CancellationToken>()),
            Times.Once
        );
        _limiter.Verify(
            x => x.RegisterFailureAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
    }

    [Fact]
    public async Task Login_WithTwoFactor_ReturnsChallengeAndNoTokens()
    {
        _repo
            .Setup(x => x.ValidateCredentialsAsync(
                It.IsAny<string>(),
                It.IsAny<string>(),
                It.IsAny<CancellationToken>()))
            .ReturnsAsync(User);
        _repo
            .Setup(x => x.GetTwoFactorStateAsync(
                User.Id,
                It.IsAny<CancellationToken>()))
            .ReturnsAsync(new TwoFactorState(true, 4));
        _jwt
            .Setup(x => x.GenerateTwoFactorChallengeToken(User.Id))
            .Returns(("challenge-token", DateTimeOffset.UtcNow.AddMinutes(5)));

        var result = await CreateSut().Handle(Command(), CancellationToken.None);

        Assert.True(result.RequiresTwoFactor);
        Assert.Null(result.Tokens);
        Assert.Equal("challenge-token", result.TwoFactorChallengeToken);
        Assert.Contains("totp", result.Methods);
        Assert.Contains("recoveryCode", result.Methods);
        _issuer.Verify(
            x => x.IssueTokensAsync(It.IsAny<AuthUserData>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
    }

    [Fact]
    public async Task Login_WithInvalidCredentials_ThrowsAuthenticationExceptionAndRecordsTheFailure()
    {
        _repo
            .Setup(x => x.ValidateCredentialsAsync(
                It.IsAny<string>(),
                It.IsAny<string>(),
                It.IsAny<CancellationToken>()))
            .ReturnsAsync((AuthUserData?)null);

        await Assert.ThrowsAsync<AuthenticationException>(
            () => CreateSut().Handle(Command(), CancellationToken.None)
        );

        _limiter.Verify(
            x => x.RegisterFailureAsync("user@example.com", It.IsAny<CancellationToken>()),
            Times.Once
        );
        _limiter.Verify(
            x => x.ResetAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
    }

    [Fact]
    public async Task Login_WhenTheAccountIsLockedOut_DoesNotCheckCredentialsAndFailsGenerically()
    {
        _limiter
            .Setup(x => x.IsLockedOutAsync("user@example.com", It.IsAny<CancellationToken>()))
            .ReturnsAsync(true);

        var exception = await Assert.ThrowsAsync<AuthenticationException>(
            () => CreateSut().Handle(Command(), CancellationToken.None)
        );

        Assert.Equal("Invalid email or password.", exception.Message);
        _repo.Verify(
            x => x.ValidateCredentialsAsync(
                It.IsAny<string>(),
                It.IsAny<string>(),
                It.IsAny<CancellationToken>()),
            Times.Never
        );
        _issuer.Verify(
            x => x.IssueTokensAsync(It.IsAny<AuthUserData>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
    }

    private sealed class FakeTransactionService : ITransactionService
    {
        public Task<ITransactionScope> BeginTransactionAsync(
            CancellationToken cancellationToken = default
        ) => Task.FromResult<ITransactionScope>(new FakeTransactionScope());

        private sealed class FakeTransactionScope : ITransactionScope
        {
            public Task CommitAsync(CancellationToken cancellationToken) => Task.CompletedTask;

            public Task RollbackAsync(CancellationToken cancellationToken) => Task.CompletedTask;

            public ValueTask DisposeAsync() => ValueTask.CompletedTask;
        }
    }
}
