using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Hodler.Domain.Users.Services;

namespace Hodler.ApiService.Tests.Users.Services;

public class ProfileServiceTests
{
    private readonly Mock<IUserRepository> _userRepoMock = new();
    private readonly Mock<IUserAuthRepository> _authRepoMock = new();

    private ProfileService CreateSut() => new(_userRepoMock.Object, _authRepoMock.Object);

    private static UserId MakeUserId(string id = "11111111-1111-1111-1111-111111111111") =>
        new(Guid.Parse(id));

    private static Domain.Users.Models.User MakeUser(UserId? userId = null, DisplayName? displayName = null, string? avatarUrl = null)
    {
        var id = userId ?? MakeUserId();
        var settings = UserSettings.Create(id, AppTheme.Dark, avatarUrl);
        return new Domain.Users.Models.User(id, settings, null, displayName);
    }

    private static AuthUserData MakeAuthData(string id = "11111111-1111-1111-1111-111111111111", string email = "test@example.com", string? displayName = null) =>
        new(id, email, displayName, null, null);

    [Fact]
    public async Task GetProfileAsync_ReturnsProfile_WhenUserExists()
    {
        var userId = MakeUserId();
        var displayName = new DisplayName("Test User");
        var user = MakeUser(userId, displayName, "/uploads/avatars/test.png");
        var authData = MakeAuthData(userId.Value.ToString(), "test@example.com", "Test User");

        _userRepoMock.Setup(r => r.FindByAsync(userId, It.IsAny<CancellationToken>())).ReturnsAsync(user);
        _authRepoMock.Setup(r => r.FindByIdAsync(userId.Value.ToString(), It.IsAny<CancellationToken>())).ReturnsAsync(authData);

        var result = await CreateSut().GetProfileAsync(userId);

        Assert.Equal(userId, result.UserId);
        Assert.Equal("test@example.com", result.Email);
        Assert.Equal(displayName, result.DisplayName);
        Assert.Equal("/uploads/avatars/test.png", result.AvatarUrl);
    }

    [Fact]
    public async Task GetProfileAsync_Throws_WhenUserNotFound()
    {
        var userId = MakeUserId();
        _userRepoMock.Setup(r => r.FindByAsync(userId, It.IsAny<CancellationToken>())).ReturnsAsync((Domain.Users.Models.User?)null);

        await Assert.ThrowsAsync<InvalidOperationException>(() => CreateSut().GetProfileAsync(userId));
    }

    [Fact]
    public async Task UpdateProfileAsync_UpdatesDisplayName()
    {
        var userId = MakeUserId();
        var oldName = new DisplayName("Old Name");
        var newName = new DisplayName("New Name");
        var user = MakeUser(userId, oldName);
        _userRepoMock.Setup(r => r.FindByAsync(userId, It.IsAny<CancellationToken>())).ReturnsAsync(user);

        await CreateSut().ModifyDisplayNameAsync(userId, newName);

        Assert.Equal(newName, user.DisplayName);
        _userRepoMock.Verify(r => r.StoreAsync(user, It.IsAny<CancellationToken>()), Times.Once);
    }

    [Fact]
    public async Task UpdateAvatarUrlAsync_UpdatesAvatarUrl()
    {
        var userId = MakeUserId();
        var user = MakeUser(userId, null, null);
        _userRepoMock.Setup(r => r.FindByAsync(userId, It.IsAny<CancellationToken>())).ReturnsAsync(user);

        await CreateSut().ChangeUserAvatarAsync(userId, "/uploads/avatars/new.png");

        Assert.Equal("/uploads/avatars/new.png", user.UserSettings.AvatarUrl);
        _userRepoMock.Verify(r => r.StoreAsync(user, It.IsAny<CancellationToken>()), Times.Once);
    }
}
