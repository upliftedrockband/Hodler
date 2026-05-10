using Hodler.Domain.Users.Models;

namespace Hodler.ApiService.Tests.Users.Models;

public class UserProfileTests
{
    [Fact]
    public void UserProfile_Creates_WithExpectedValues()
    {
        var userId = new UserId(Guid.Parse("11111111-1111-1111-1111-111111111111"));
        var displayName = new DisplayName("Test User");
        var profile = new UserProfile(userId, "test@example.com", displayName, "/avatar.png");

        Assert.Equal(userId, profile.UserId);
        Assert.Equal("test@example.com", profile.Email);
        Assert.Equal(displayName, profile.DisplayName);
        Assert.Equal("/avatar.png", profile.AvatarUrl);
    }

    [Fact]
    public void UserProfile_AllowsNullDisplayName()
    {
        var userId = new UserId(Guid.NewGuid());
        var profile = new UserProfile(userId, "test@example.com", null, null);

        Assert.Null(profile.DisplayName);
        Assert.Null(profile.AvatarUrl);
    }
}
