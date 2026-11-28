using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using Hodler.Application.Users.Commands.TwoFactor;
using Hodler.Application.Users.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Logging.Abstractions;

namespace Hodler.ApiService.Tests.Users;

public class VerifyTwoFactorCommandTests
{
    private readonly Mock<IUserAuthRepository> _repo = new();
    private readonly Mock<IAuthTokenIssuer> _issuer = new();
    private readonly Mock<IJwtTokenService> _jwt = new();
    private readonly Mock<ITwoFactorChallengeStore> _store = new();

    private VerifyTwoFactorCommandHandler CreateSut() => new(
        _repo.Object,
        _issuer.Object,
        _jwt.Object,
        _store.Object,
        new FakeTransactionService(),
        NullLogger<VerifyTwoFactorCommandHandler>.Instance
    );

    private static ClaimsPrincipal Principal() => new(
        new ClaimsIdentity(
            [
                new Claim(JwtRegisteredClaimNames.Sub, "user-1"),
                new Claim(JwtRegisteredClaimNames.Jti, "jti-1"),
                new Claim(
                    JwtRegisteredClaimNames.Exp,
                    DateTimeOffset.UtcNow.AddMinutes(5).ToUnixTimeSeconds().ToString()
                ),
            ],
            "test"
        )
    );

    [Fact]
    public async Task Verify_WithValidTotp_ConsumesChallengeAndIssuesTokens()
    {
        _jwt
            .Setup(x => x.ValidateTwoFactorChallengeToken("challenge"))
            .Returns(Principal());
        _store
            .Setup(x => x.IsConsumedAsync("jti-1", It.IsAny<CancellationToken>()))
            .ReturnsAsync(false);
        _repo
            .Setup(x => x.VerifyTotpAsync(
                "user-1",
                "123456",
                It.IsAny<CancellationToken>()))
            .ReturnsAsync(true);
        _repo
            .Setup(x => x.FindByIdAsync("user-1", It.IsAny<CancellationToken>()))
            .ReturnsAsync(new AuthUserData("user-1", "u@example.com", null, null, null));

        var tokens = new AuthTokens(
            "access",
            DateTimeOffset.UtcNow.AddMinutes(15),
            "refresh",
            DateTimeOffset.UtcNow.AddDays(7)
        );
        _issuer
            .Setup(x => x.IssueTokensAsync(
                It.IsAny<AuthUserData>(),
                It.IsAny<CancellationToken>()))
            .ReturnsAsync(tokens);

        var result = await CreateSut().Handle(
            new VerifyTwoFactorCommand("challenge", "123456", "totp"),
            CancellationToken.None
        );

        Assert.Same(tokens, result);
        _store.Verify(
            x => x.ConsumeAsync(
                "jti-1",
                It.IsAny<DateTimeOffset>(),
                It.IsAny<CancellationToken>()),
            Times.Once
        );
    }

    [Fact]
    public async Task Verify_WithConsumedChallenge_RejectsWithoutCheckingCode()
    {
        _jwt
            .Setup(x => x.ValidateTwoFactorChallengeToken("challenge"))
            .Returns(Principal());
        _store
            .Setup(x => x.IsConsumedAsync("jti-1", It.IsAny<CancellationToken>()))
            .ReturnsAsync(true);

        await Assert.ThrowsAsync<AuthenticationException>(
            () => CreateSut().Handle(
                new VerifyTwoFactorCommand("challenge", "123456", "totp"),
                CancellationToken.None
            )
        );

        _repo.Verify(
            x => x.VerifyTotpAsync(
                It.IsAny<string>(),
                It.IsAny<string>(),
                It.IsAny<CancellationToken>()),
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
