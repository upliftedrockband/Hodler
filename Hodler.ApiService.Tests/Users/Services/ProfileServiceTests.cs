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

    private static Domain.Users.Models.User MakeUser(
        UserId? userId = null,
        Email? email = null,
        DisplayName? displayName = null,
        byte[]? avatarBlob = null,
        string? avatarContentType = null)
    {
        var id = userId ?? MakeUserId();
        var e = email ?? new Email("test@example.com");
        var settings = UserSettings.Create(id, AppTheme.Dark, avatarBlob, avatarContentType);
        return new Domain.Users.Models.User(id, e, settings, null, displayName);
    }

    private static AuthUserData MakeAuthData(
        string id = "11111111-1111-1111-1111-111111111111",
        string email = "test@example.com",
        string? displayName = null) =>
        new(id, email, displayName, null, null);

    [Fact]
    public async Task GetProfileAsync_ReturnsProfile_WhenUserExists()
    {
        var userId = MakeUserId();
        var displayName = new DisplayName("Test User");
        var avatarBlob = new byte[] { 1, 2, 3 };
        var user = MakeUser(userId, displayName: displayName, avatarBlob: avatarBlob, avatarContentType: "image/png");
        var authData = MakeAuthData(userId.Value.ToString(), "test@example.com", "Test User");

        _userRepoMock.Setup(r => r.FindByAsync(userId, It.IsAny<CancellationToken>())).ReturnsAsync(user);
        _authRepoMock.Setup(r => r.FindByIdAsync(userId.Value.ToString(), It.IsAny<CancellationToken>())).ReturnsAsync(authData);

        var result = await CreateSut().GetProfileAsync(userId);

        Assert.Equal(userId, result.UserId);
        Assert.Equal("test@example.com", result.Email.Value);
        Assert.Equal(displayName, result.DisplayName);
        Assert.Equal(avatarBlob, result.AvatarBlob);
        Assert.Equal("image/png", result.AvatarContentType);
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
        var user = MakeUser(userId, displayName: oldName);
        _userRepoMock.Setup(r => r.FindByAsync(userId, It.IsAny<CancellationToken>())).ReturnsAsync(user);

        await CreateSut().ModifyDisplayNameAsync(userId, newName);

        Assert.Equal(newName, user.DisplayName);
        _userRepoMock.Verify(r => r.StoreAsync(user, It.IsAny<CancellationToken>()), Times.Once);
    }

    [Fact]
    public async Task SetAvatarAsync_UpdatesAvatarBlob()
    {
        var userId = MakeUserId();
        var user = MakeUser(userId, avatarBlob: null, avatarContentType: null);
        var blob = new byte[] { 9, 8, 7 };
        _userRepoMock.Setup(r => r.FindByAsync(userId, It.IsAny<CancellationToken>())).ReturnsAsync(user);

        await CreateSut().SetAvatarAsync(userId, blob, "image/jpeg");

        Assert.Equal(blob, user.UserSettings.AvatarBlob);
        Assert.Equal("image/jpeg", user.UserSettings.AvatarContentType);
        _userRepoMock.Verify(r => r.StoreAsync(user, It.IsAny<CancellationToken>()), Times.Once);
    }
}
