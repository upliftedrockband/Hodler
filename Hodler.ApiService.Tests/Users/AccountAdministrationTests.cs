using System.IdentityModel.Tokens.Jwt;
using System.Net.Mail;
using System.Security.Claims;
using Hodler.Application.Auth;
using Hodler.Application.Users.Commands.Admin;
using Hodler.Application.Users.Commands.CompletePasswordChange;
using Hodler.Application.Users.Commands.DeleteAccount;
using Hodler.Application.Users.Services;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.Shared.Exceptions;
using Hodler.Domain.Shared.Failures;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Shared.Ports;
using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Failures;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Internal;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace Hodler.ApiService.Tests.Users;

public class AccountAdministrationTests
{
    private readonly Mock<IUserAuthRepository> _auth = new();
    private readonly Mock<IUserAdministrationRepository> _admin = new();
    private readonly Mock<IUserRegistry> _registry = new();
    private readonly Mock<IUserDeletionService> _deletion = new();
    private readonly Mock<IJwtTokenService> _jwt = new();
    private readonly Mock<IAuthTokenIssuer> _issuer = new();
    private readonly Mock<ITwoFactorChallengeStore> _challenges = new();
    private readonly Mock<IMarketFeedSettingsStore> _settings = new();

    private static readonly AuthTokens Tokens = new(
        "access", DateTimeOffset.UtcNow.AddMinutes(15), "refresh", DateTimeOffset.UtcNow.AddDays(7));

    private static readonly string SelfId = Guid.Parse("11111111-1111-1111-1111-111111111111").ToString();

    private static readonly AuthUserData User = new("u1", "a@example.com", null, null, null);

    private static ManagedUser Managed(string id = "u1", bool isAdmin = false, bool mustChange = false) =>
        new(id, $"{id}@example.com", null, isAdmin, mustChange, false, DateTimeOffset.UtcNow);

    private static ClaimsPrincipal PasswordChangePrincipal(string userId = "u1", string jti = "jti-1", int expiresInMinutes = 10)
    {
        var identity = new ClaimsIdentity([
            new Claim(JwtRegisteredClaimNames.Sub, userId),
            new Claim(JwtRegisteredClaimNames.Jti, jti),
            new Claim(JwtRegisteredClaimNames.Exp, DateTimeOffset.UtcNow.AddMinutes(expiresInMinutes).ToUnixTimeSeconds().ToString())
        ]);
        return new ClaimsPrincipal(identity);
    }

    private CompletePasswordChangeCommandHandler CompleteSut() => new(
        _admin.Object, _auth.Object, _issuer.Object, _jwt.Object, _challenges.Object,
        new FakeTransactionService(), NullLogger<CompletePasswordChangeCommandHandler>.Instance);

    private DeleteAccountCommandHandler DeleteSut() => new(
        _auth.Object, _admin.Object, _deletion.Object,
        new FakeTransactionService(), NullLogger<DeleteAccountCommandHandler>.Instance);

    private DeleteUserByAdminCommandHandler AdminDeleteSut() => new(
        _auth.Object, _admin.Object, _deletion.Object,
        new FakeTransactionService(), NullLogger<DeleteUserByAdminCommandHandler>.Instance);

    // ---- temporary passwords -------------------------------------------------------------

    [Fact]
    public void TemporaryPassword_AlwaysSatisfiesThePolicy()
    {
        for (var i = 0; i < 200; i++)
        {
            var password = TemporaryPasswordGenerator.Generate();
            Assert.True(password.Length >= AuthConfiguration.PasswordMinLength);
            Assert.Contains(password, char.IsUpper);
            Assert.Contains(password, char.IsLower);
            Assert.Contains(password, char.IsDigit);
            Assert.Contains(password, c => !char.IsLetterOrDigit(c));
        }
    }

    // ---- password-change token -----------------------------------------------------------

    [Fact]
    public void PasswordChangeToken_IsOnlyValidForItsOwnPurpose()
    {
        var settings = new JwtSettings
        {
            Issuer = "issuer", Audience = "audience", SecretKey = new string('k', 48),
            AccessTokenExpiryMinutes = 15, RefreshTokenExpiryDays = 7, TwoFactorChallengeExpiryMinutes = 5
        };
        var clock = new Mock<ISystemClock>();
        clock.SetupGet(c => c.UtcNow).Returns(DateTimeOffset.UtcNow);
        var jwt = new JwtService(Options.Create(settings), clock.Object);

        var (token, _) = jwt.GeneratePasswordChangeToken("u1");

        Assert.NotNull(jwt.ValidatePasswordChangeToken(token));
        Assert.Null(jwt.ValidateTwoFactorChallengeToken(token));
        Assert.Null(jwt.ValidatePasswordChangeToken(jwt.GenerateTwoFactorChallengeToken("u1").Token));
        Assert.Null(jwt.ValidatePasswordChangeToken("not-a-token"));
    }

    // ---- complete forced password change -------------------------------------------------

    [Fact]
    public async Task CompletePasswordChange_WithoutTwoFactor_IssuesTokens()
    {
        _jwt.Setup(x => x.ValidatePasswordChangeToken("token")).Returns(PasswordChangePrincipal());
        _challenges.Setup(x => x.IsConsumedAsync("jti-1", It.IsAny<CancellationToken>())).ReturnsAsync(false);
        _admin.Setup(x => x.CompletePasswordChangeAsync("u1", "NewPassword1!", It.IsAny<CancellationToken>())).ReturnsAsync(Managed(mustChange: false));
        _auth.Setup(x => x.FindByIdAsync("u1", It.IsAny<CancellationToken>())).ReturnsAsync(User);
        _auth.Setup(x => x.GetTwoFactorStateAsync(It.IsAny<string>(), It.IsAny<CancellationToken>())).ReturnsAsync(new TwoFactorState(false, 0));
        _issuer.Setup(x => x.IssueTokensAsync(User, It.IsAny<CancellationToken>())).ReturnsAsync(Tokens);

        var result = await CompleteSut().Handle(new CompletePasswordChangeCommand("token", new UserPassword("NewPassword1!")), CancellationToken.None);

        Assert.False(result.RequiresTwoFactor);
        Assert.Same(Tokens, result.Tokens);
        _challenges.Verify(x => x.ConsumeAsync("jti-1", It.IsAny<DateTimeOffset>(), It.IsAny<CancellationToken>()), Times.Once);
    }

    [Fact]
    public async Task CompletePasswordChange_WithTwoFactor_AsksForTheSecondFactor()
    {
        _jwt.Setup(x => x.ValidatePasswordChangeToken("token")).Returns(PasswordChangePrincipal());
        _challenges.Setup(x => x.IsConsumedAsync("jti-1", It.IsAny<CancellationToken>())).ReturnsAsync(false);
        _admin.Setup(x => x.CompletePasswordChangeAsync("u1", "NewPassword1!", It.IsAny<CancellationToken>())).ReturnsAsync(Managed(mustChange: false));
        _auth.Setup(x => x.FindByIdAsync("u1", It.IsAny<CancellationToken>())).ReturnsAsync(User);
        _auth.Setup(x => x.GetTwoFactorStateAsync(It.IsAny<string>(), It.IsAny<CancellationToken>())).ReturnsAsync(new TwoFactorState(true, 5));
        _jwt.Setup(x => x.GenerateTwoFactorChallengeToken("u1"))
            .Returns(("two-factor", DateTimeOffset.UtcNow.AddMinutes(5)));

        var result = await CompleteSut().Handle(new CompletePasswordChangeCommand("token", new UserPassword("NewPassword1!")), CancellationToken.None);

        Assert.True(result.RequiresTwoFactor);
        Assert.Equal("two-factor", result.TwoFactorChallengeToken);
        _issuer.Verify(x => x.IssueTokensAsync(It.IsAny<AuthUserData>(), It.IsAny<CancellationToken>()), Times.Never);
    }

    [Fact]
    public async Task CompletePasswordChange_RejectsAnExpiredOrUsedToken()
    {
        _jwt.Setup(x => x.ValidatePasswordChangeToken("token")).Returns(PasswordChangePrincipal());
        _challenges.Setup(x => x.IsConsumedAsync("jti-1", It.IsAny<CancellationToken>())).ReturnsAsync(true);
        await Assert.ThrowsAsync<AuthenticationException>(() =>
            CompleteSut().Handle(new CompletePasswordChangeCommand("token", new UserPassword("NewPassword1!")), CancellationToken.None));

        _jwt.Setup(x => x.ValidatePasswordChangeToken("bad")).Returns((ClaimsPrincipal?)null);
        await Assert.ThrowsAsync<AuthenticationException>(() =>
            CompleteSut().Handle(new CompletePasswordChangeCommand("bad", new UserPassword("NewPassword1!")), CancellationToken.None));

        _admin.Verify(x => x.CompletePasswordChangeAsync(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<CancellationToken>()), Times.Never);
    }

    // ---- deleting accounts ---------------------------------------------------------------

    [Fact]
    public async Task DeleteAccount_RequiresTheRightPassword()
    {
        _auth.Setup(x => x.CheckPasswordAsync(It.IsAny<string>(), "WrongPassword1!", It.IsAny<CancellationToken>())).ReturnsAsync(false);

        await Assert.ThrowsAsync<AuthenticationException>(() =>
            DeleteSut().Handle(new DeleteAccountCommand(new UserId(Guid.Parse("00000000-0000-0000-0000-000000000001")), new UserPassword("WrongPassword1!"), null), CancellationToken.None));
        _deletion.Verify(x => x.DeleteUserAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()), Times.Never);
    }

    [Fact]
    public async Task DeleteAccount_WithTwoFactor_RequiresAValidCode()
    {
        SetPasswordOk();
        _auth.Setup(x => x.GetTwoFactorStateAsync(It.IsAny<string>(), It.IsAny<CancellationToken>())).ReturnsAsync(new TwoFactorState(true, 3));
        _auth.Setup(x => x.VerifySecondFactorAsync(It.IsAny<string>(), "code", It.IsAny<CancellationToken>())).ReturnsAsync(false);

        await Assert.ThrowsAsync<AuthenticationException>(() => DeleteSut().Handle(Delete("code"), CancellationToken.None));
        _auth.Verify(x => x.VerifySecondFactorAsync(It.IsAny<string>(), "code", It.IsAny<CancellationToken>()), Times.Once);
        _deletion.Verify(x => x.DeleteUserAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()), Times.Never);
    }

    [Fact]
    public async Task DeleteAccount_LastAdministratorWithOtherUsers_IsRefused()
    {
        SetPasswordOk();
        _auth.Setup(x => x.GetTwoFactorStateAsync(It.IsAny<string>(), It.IsAny<CancellationToken>())).ReturnsAsync(new TwoFactorState(false, 0));
        _admin.Setup(x => x.ListUsersAsync(It.IsAny<CancellationToken>()))
            .ReturnsAsync([Managed(SelfId, isAdmin: true), Managed("u2")]);

        var exception = await Assert.ThrowsAnyAsync<DomainException>(() => DeleteSut().Handle(Delete(null), CancellationToken.None));

        Assert.IsType<DomainException<LastAdministratorFailure>>(exception);
        _deletion.Verify(x => x.DeleteUserAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()), Times.Never);
    }

    [Fact]
    public async Task DeleteAccount_SoleAdministratorAndSoleUser_IsAllowed()
    {
        SetPasswordOk();
        _auth.Setup(x => x.GetTwoFactorStateAsync(It.IsAny<string>(), It.IsAny<CancellationToken>())).ReturnsAsync(new TwoFactorState(false, 0));
        _admin.Setup(x => x.ListUsersAsync(It.IsAny<CancellationToken>())).ReturnsAsync([Managed(SelfId, isAdmin: true)]);

        await DeleteSut().Handle(Delete(null), CancellationToken.None);

        _deletion.Verify(x => x.DeleteUserAsync(SelfId, It.IsAny<CancellationToken>()), Times.Once);
    }

    [Fact]
    public async Task DeleteAccount_RegularUser_IsDeletedWithAllData()
    {
        SetPasswordOk();
        _auth.Setup(x => x.GetTwoFactorStateAsync(It.IsAny<string>(), It.IsAny<CancellationToken>())).ReturnsAsync(new TwoFactorState(false, 0));
        _admin.Setup(x => x.ListUsersAsync(It.IsAny<CancellationToken>())).ReturnsAsync([Managed(SelfId), Managed("u2", isAdmin: true)]);

        await DeleteSut().Handle(Delete(null), CancellationToken.None);

        _deletion.Verify(x => x.DeleteUserAsync(SelfId, It.IsAny<CancellationToken>()), Times.Once);
    }

    [Fact]
    public async Task AdminDelete_CannotTargetSelf_AndDeletesOthers()
    {
        await Assert.ThrowsAnyAsync<DomainException>(() =>
            AdminDeleteSut().Handle(new DeleteUserByAdminCommand("u1", "u1"), CancellationToken.None));
        _deletion.Verify(x => x.DeleteUserAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()), Times.Never);

        _auth.Setup(x => x.GetTwoFactorStateAsync(It.IsAny<string>(), It.IsAny<CancellationToken>())).ReturnsAsync(new TwoFactorState(false, 0));
        _admin.Setup(x => x.ListUsersAsync(It.IsAny<CancellationToken>()))
            .ReturnsAsync([Managed(SelfId, isAdmin: true), Managed("u2")]);
        await AdminDeleteSut().Handle(new DeleteUserByAdminCommand("u1", "u2"), CancellationToken.None);
        _deletion.Verify(x => x.DeleteUserAsync("u2", It.IsAny<CancellationToken>()), Times.Once);
    }

    // ---- admin commands ------------------------------------------------------------------

    [Fact]
    public async Task CreateUser_GeneratesATemporaryPasswordAndRequiresAChange()
    {
        string? captured = null;
        _admin.Setup(x => x.CreateUserAsync("new@example.com", It.IsAny<string>(), true, It.IsAny<CancellationToken>()))
            .Callback<string, string, bool, CancellationToken>((_, password, _, _) => captured = password)
            .ReturnsAsync((string email, string password, bool _, CancellationToken _) => new CreatedUser("u9", email, password));

        var created = await new CreateUserCommandHandler(_admin.Object, new FakeTransactionService(), NullLogger<CreateUserCommandHandler>.Instance)
            .Handle(new CreateUserCommand(new MailAddress("new@example.com"), true), CancellationToken.None);

        Assert.Equal("u9", created.Id);
        Assert.NotNull(captured);
        Assert.Equal(captured, created.TemporaryPassword);
        Assert.Contains(captured!, char.IsDigit);
    }

    [Fact]
    public async Task AdminActions_CannotTargetOwnAccount()
    {
        var reset = new ResetUserPasswordCommandHandler(_admin.Object, new FakeTransactionService(), NullLogger<ResetUserPasswordCommandHandler>.Instance);
        var promote = new SetUserAdministratorCommandHandler(_admin.Object, new FakeTransactionService(), NullLogger<SetUserAdministratorCommandHandler>.Instance);

        await Assert.ThrowsAnyAsync<DomainException>(() => reset.Handle(new ResetUserPasswordCommand("u1", "u1"), CancellationToken.None));
        await Assert.ThrowsAnyAsync<DomainException>(() => promote.Handle(new SetUserAdministratorCommand("u1", "u1", false), CancellationToken.None));
        _admin.Verify(x => x.ResetPasswordAsync(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<CancellationToken>()), Times.Never);
        _admin.Verify(x => x.SetAdministratorAsync(It.IsAny<string>(), It.IsAny<bool>(), It.IsAny<CancellationToken>()), Times.Never);
    }

    [Fact]
    public async Task ResetPassword_ReturnsTheNewTemporaryPassword()
    {
        _admin.Setup(x => x.ResetPasswordAsync("u2", It.IsAny<string>(), It.IsAny<CancellationToken>())).ReturnsAsync(Managed("u2", mustChange: true));
        var handler = new ResetUserPasswordCommandHandler(_admin.Object, new FakeTransactionService(), NullLogger<ResetUserPasswordCommandHandler>.Instance);

        var temporary = await handler.Handle(new ResetUserPasswordCommand("u1", "u2"), CancellationToken.None);

        Assert.True(temporary.Length >= 8);
    }

    // ---- market feeds switch -------------------------------------------------------------

    [Fact]
    public async Task SetMarketFeeds_PersistsAndFlipsTheRuntimeSwitch()
    {
        var feedsSwitch = new MarketFeedsSwitch();
        var handler = new SetMarketFeedsCommandHandler(_settings.Object, feedsSwitch, new FakeTransactionService(), NullLogger<SetMarketFeedsCommandHandler>.Instance);

        await handler.Handle(new SetMarketFeedsCommand(false), CancellationToken.None);

        _settings.Verify(x => x.SaveMarketFeedsEnabledAsync(false, It.IsAny<CancellationToken>()), Times.Once);
        Assert.False(feedsSwitch.IsEnabled);

        await handler.Handle(new SetMarketFeedsCommand(true), CancellationToken.None);
        Assert.True(feedsSwitch.IsEnabled);
    }

    // ---- failure messages ----------------------------------------------------------------

    [Fact]
    public void EveryUsersFailure_HasAResourceMessage()
    {
        Failure[] failures =
        [
            new UserDoesNotExistFailure("u1"),
            new UserAlreadyExistsFailure("a@example.com"),
            new LastAdministratorFailure(),
            new SelfAdministrationFailure()
        ];

        foreach (var failure in failures)
            failure.EnsureMessageIsDefined();
    }

    private void SetPasswordOk() =>
        _auth.Setup(x => x.CheckPasswordAsync(It.IsAny<string>(), "Password1!", It.IsAny<CancellationToken>())).ReturnsAsync(true);

    private static DeleteAccountCommand Delete(string? code) =>
        new(new UserId(Guid.Parse("11111111-1111-1111-1111-111111111111")), new UserPassword("Password1!"), code);

    private sealed class FakeTransactionService : ITransactionService
    {
        public Task<ITransactionScope> BeginTransactionAsync(CancellationToken cancellationToken = default) =>
            Task.FromResult<ITransactionScope>(new FakeTransactionScope());

        private sealed class FakeTransactionScope : ITransactionScope
        {
            public Task CommitAsync(CancellationToken cancellationToken) => Task.CompletedTask;
            public Task RollbackAsync(CancellationToken cancellationToken) => Task.CompletedTask;
            public ValueTask DisposeAsync() => ValueTask.CompletedTask;
        }
    }
}
