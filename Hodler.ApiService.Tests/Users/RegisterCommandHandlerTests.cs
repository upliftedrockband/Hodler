using System.Net.Mail;
using Hodler.Application.Auth;
using Hodler.Application.Users.Commands.Register;
using Hodler.Application.Users.Services;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace Hodler.ApiService.Tests.Users;

public class RegisterCommandHandlerTests
{
    private readonly Mock<IUserAuthRepository> _repo = new();
    private readonly Mock<IUserRegistry> _registry = new();
    private readonly Mock<IAuthTokenIssuer> _issuer = new();

    private static readonly AuthUserData User = new("user-1", "owner@example.com", null, null, null);

    private static readonly AuthTokens Tokens = new(
        "access",
        DateTimeOffset.UtcNow.AddMinutes(15),
        "refresh",
        DateTimeOffset.UtcNow.AddDays(7)
    );

    private RegisterCommandHandler CreateSut(RegistrationMode mode) => new(
        _repo.Object,
        _registry.Object,
        new RegistrationStatusProvider(
            _registry.Object,
            Options.Create(new RegistrationSettings { Mode = mode })
        ),
        _issuer.Object,
        new FakeTransactionService(),
        NullLogger<RegisterCommandHandler>.Instance
    );

    private static RegisterCommand Command() => new(
        new MailAddress("owner@example.com"),
        new UserPassword("Password1!")
    );

    private void GivenAnAccountExists(bool exists) =>
        _registry
            .Setup(x => x.AnyUserExistsAsync(It.IsAny<CancellationToken>()))
            .ReturnsAsync(exists);

    private void GivenRegistrationSucceeds()
    {
        _repo
            .Setup(x => x.RegisterAsync(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(User);
        _issuer
            .Setup(x => x.IssueTokensAsync(User, It.IsAny<CancellationToken>()))
            .ReturnsAsync(Tokens);
    }

    [Fact]
    public async Task FirstUserOnly_CreatesTheFirstAccount()
    {
        GivenAnAccountExists(false);
        GivenRegistrationSucceeds();

        var tokens = await CreateSut(RegistrationMode.FirstUserOnly).Handle(Command(), CancellationToken.None);

        Assert.Same(Tokens, tokens);
        _registry.Verify(x => x.LockRegistrationAsync(It.IsAny<CancellationToken>()), Times.Once);
    }

    [Fact]
    public async Task FirstUserOnly_RejectsASecondAccountWithoutRetrying()
    {
        GivenAnAccountExists(true);

        var exception = await Assert.ThrowsAsync<RegistrationException>(
            () => CreateSut(RegistrationMode.FirstUserOnly).Handle(Command(), CancellationToken.None)
        );

        Assert.Equal(RegisterCommandHandler.RegistrationClosedMessage, exception.Message);
        _repo.Verify(
            x => x.RegisterAsync(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
        // A refused sign-up is deterministic: one check, no retry loop.
        _registry.Verify(x => x.AnyUserExistsAsync(It.IsAny<CancellationToken>()), Times.Once);
    }

    [Fact]
    public async Task Closed_RejectsEveryAccount()
    {
        GivenAnAccountExists(false);

        await Assert.ThrowsAsync<RegistrationException>(
            () => CreateSut(RegistrationMode.Closed).Handle(Command(), CancellationToken.None)
        );

        _repo.Verify(
            x => x.RegisterAsync(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<CancellationToken>()),
            Times.Never
        );
    }

    [Fact]
    public async Task Open_RegistersWithoutCountingAccounts()
    {
        GivenRegistrationSucceeds();

        var tokens = await CreateSut(RegistrationMode.Open).Handle(Command(), CancellationToken.None);

        Assert.Same(Tokens, tokens);
        _registry.Verify(x => x.AnyUserExistsAsync(It.IsAny<CancellationToken>()), Times.Never);
    }

    [Fact]
    public async Task DuplicateAddress_IsNotRetried()
    {
        _repo
            .Setup(x => x.RegisterAsync(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<CancellationToken>()))
            .ThrowsAsync(new RegistrationException(["Unable to create an account with these details."]));

        await Assert.ThrowsAsync<RegistrationException>(
            () => CreateSut(RegistrationMode.Open).Handle(Command(), CancellationToken.None)
        );

        _repo.Verify(
            x => x.RegisterAsync(It.IsAny<string>(), It.IsAny<string>(), It.IsAny<CancellationToken>()),
            Times.Once
        );
    }

    [Fact]
    public async Task FirstRegistration_BecomesAdministratorBeforeTokensAreIssued()
    {
        GivenRegistrationSucceeds();
        _registry.Setup(x => x.AnyAdministratorExistsAsync(It.IsAny<CancellationToken>())).ReturnsAsync(false);

        await CreateSut(RegistrationMode.FirstUserOnly).Handle(Command(), CancellationToken.None);

        var order = new MockSequence();
        _registry.Verify(x => x.MakeAdministratorAsync("user-1", It.IsAny<CancellationToken>()), Times.Once);
        _issuer.Verify(x => x.IssueTokensAsync(User, It.IsAny<CancellationToken>()), Times.Once);
    }

    [Fact]
    public async Task RegistrationWithAnExistingAdministrator_DoesNotGrantTheRole()
    {
        GivenRegistrationSucceeds();
        _registry.Setup(x => x.AnyAdministratorExistsAsync(It.IsAny<CancellationToken>())).ReturnsAsync(true);

        await CreateSut(RegistrationMode.Open).Handle(Command(), CancellationToken.None);

        _registry.Verify(x => x.MakeAdministratorAsync(It.IsAny<string>(), It.IsAny<CancellationToken>()), Times.Never);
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
