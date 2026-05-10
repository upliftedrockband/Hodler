using Hodler.Domain.Users.Models;

namespace Hodler.ApiService.Tests.Users.Models;

public class UserProfileTests
{
    [Fact]
    public void UserProfile_Creates_WithExpectedValues()
    {
        var userId = new UserId(Guid.Parse("11111111-1111-1111-1111-111111111111"));
        var email = new Email("test@example.com");
        var displayName = new DisplayName("Test User");
        var avatarBlob = new byte[] { 1, 2, 3 };
        var profile = new UserProfile(userId, email, displayName, avatarBlob, "image/png");

        Assert.Equal(userId, profile.UserId);
        Assert.Equal(email, profile.Email);
        Assert.Equal(displayName, profile.DisplayName);
        Assert.Equal(avatarBlob, profile.AvatarBlob);
        Assert.Equal("image/png", profile.AvatarContentType);
    }

    [Fact]
    public void UserProfile_AllowsNullAvatar()
    {
        var userId = new UserId(Guid.NewGuid());
        var email = new Email("test@example.com");
        var displayName = new DisplayName("Test");
        var profile = new UserProfile(userId, email, displayName, null, null);

        Assert.Null(profile.AvatarBlob);
        Assert.Null(profile.AvatarContentType);
    }
}
