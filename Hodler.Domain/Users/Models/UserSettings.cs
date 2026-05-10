namespace Hodler.Domain.Users.Models;

public class UserSettings
{
    public Guid UserSettingsId { get; }
    public UserId UserId { get; }
    public AppTheme Theme { get; }
    public byte[]? AvatarBlob { get; }
    public string? AvatarContentType { get; }

    public UserSettings(
        Guid userSettingsId,
        UserId userId,
        AppTheme? theme = null,
        byte[]? avatarBlob = null,
        string? avatarContentType = null
    )
    {
        ArgumentNullException.ThrowIfNull(userId);

        UserSettingsId = userSettingsId;
        UserId = userId;
        Theme = theme ?? AppTheme.Dark;
        AvatarBlob = avatarBlob;
        AvatarContentType = avatarContentType;
    }

    public static UserSettings Create(
        UserId userId,
        AppTheme theme = AppTheme.Dark,
        byte[]? avatarBlob = null,
        string? avatarContentType = null
    ) => new(Guid.NewGuid(), userId, theme, avatarBlob, avatarContentType);

    public UserSettings WithAvatar(byte[]? blob, string? contentType) =>
        new(UserSettingsId, UserId, Theme, blob, contentType);
}
