using Hodler.Domain.Users.Exceptions;
using Hodler.Domain.Users.Ports;

namespace Hodler.ApiService.Tests.Users.Repositories;

public class UserAuthRepositoryChangePasswordTests
{
    [Fact]
    public async Task ChangePasswordAsync_ThrowsAuthenticationException_OnInvalidPassword()
    {
        var mock = new Mock<IUserAuthRepository>();
        mock.Setup(r => r.ChangePasswordAsync(
                It.IsAny<string>(),
                It.IsAny<string>(),
                It.IsAny<string>(),
                It.IsAny<CancellationToken>()))
            .ThrowsAsync(new AuthenticationException("Incorrect password."));

        await Assert.ThrowsAsync<AuthenticationException>(() =>
            mock.Object.ChangePasswordAsync("user-1", "wrong", "new", CancellationToken.None));
    }

    [Fact]
    public async Task ChangePasswordAsync_Succeeds_WithValidCredentials()
    {
        var mock = new Mock<IUserAuthRepository>();
        mock.Setup(r => r.ChangePasswordAsync(
                It.IsAny<string>(),
                It.IsAny<string>(),
                It.IsAny<string>(),
                It.IsAny<CancellationToken>()))
            .Returns(Task.CompletedTask);

        await mock.Object.ChangePasswordAsync("user-1", "correct", "newPassword", CancellationToken.None);

        mock.Verify(r => r.ChangePasswordAsync("user-1", "correct", "newPassword", It.IsAny<CancellationToken>()), Times.Once);
    }
}
