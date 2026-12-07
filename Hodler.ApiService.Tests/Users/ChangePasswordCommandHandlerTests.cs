using Hodler.Application.Users.Commands.ChangePassword;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Logging.Abstractions;

namespace Hodler.ApiService.Tests.Users;

public class ChangePasswordCommandHandlerTests
{
    private readonly Mock<IUserAuthRepository> _repo = new();

    private static readonly UserId User = new(Guid.NewGuid());

    private ChangePasswordCommandHandler CreateSut() => new(
        _repo.Object,
        new FakeTransactionService(),
        NullLogger<ChangePasswordCommandHandler>.Instance
    );

    private static ChangePasswordCommand Command() => new(
        User,
        new UserPassword("OldPassword1!"),
        new UserPassword("NewPassword2!")
    );

    [Fact]
    public async Task ChangePassword_RevokesTheStoredRefreshToken()
    {
        var result = await CreateSut().Handle(Command(), CancellationToken.None);

        Assert.True(result);
        _repo.Verify(
            x => x.ChangePasswordAsync(
                User.Value.ToString(),
                "OldPassword1!",
                "NewPassword2!",
                It.IsAny<CancellationToken>()),
            Times.Once
        );
        _repo.Verify(
            x => x.UpdateRefreshTokenAsync(
                User.Value.ToString(),
                null,
                null,
                It.IsAny<CancellationToken>()),
            Times.Once
        );
    }

    [Fact]
    public async Task ChangePassword_WhenTheCurrentPasswordIsWrong_PropagatesAndDoesNotTouchTheToken()
    {
        _repo
            .Setup(x => x.ChangePasswordAsync(
                It.IsAny<string>(),
                It.IsAny<string>(),
                It.IsAny<string>(),
                It.IsAny<CancellationToken>()))
            .ThrowsAsync(new Hodler.Domain.Users.Exceptions.AuthenticationException("Invalid password."));

        await Assert.ThrowsAsync<Hodler.Domain.Users.Exceptions.AuthenticationException>(
            () => CreateSut().Handle(Command(), CancellationToken.None)
        );

        _repo.Verify(
            x => x.UpdateRefreshTokenAsync(
                It.IsAny<string>(),
                It.IsAny<string?>(),
                It.IsAny<DateTimeOffset?>(),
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
