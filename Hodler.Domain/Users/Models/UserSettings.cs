namespace Hodler.Domain.Users.Models;

public class UserSettings
{
    public Guid UserSettingsId { get; }
    public UserId UserId { get; }
    public AppTheme Theme { get; }
    public string? AvatarUrl { get; }

    public UserSettings(
        Guid userSettingsId,
        UserId userId,
        AppTheme? theme = null,
        string? avatarUrl = null
    )
    {
        ArgumentNullException.ThrowIfNull(userId);

        UserSettingsId = userSettingsId;
        UserId = userId;
        Theme = theme ?? AppTheme.Dark;
        AvatarUrl = avatarUrl;
    }

    public static UserSettings Create(UserId userId, AppTheme theme = AppTheme.Dark, string? avatarUrl = null) => new(Guid.NewGuid(), userId, theme, avatarUrl);

    public UserSettings WithAvatarUrl(string? avatarUrl) => new(UserSettingsId, UserId, Theme, avatarUrl);
}