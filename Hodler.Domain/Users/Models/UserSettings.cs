namespace Hodler.Domain.Users.Models;

public class UserSettings
{
    public Guid UserSettingsId { get; }
    public UserId UserId { get; }
    public AppTheme Theme { get; }
    public byte[]? AvatarBlob { get; }
    public string? AvatarContentType { get; }
    public string Language { get; }

    public UserSettings(
        Guid userSettingsId,
        UserId userId,
        AppTheme? theme = null,
        byte[]? avatarBlob = null,
        string? avatarContentType = null,
        string language = "en"
    )
    {
        ArgumentNullException.ThrowIfNull(userId);

        UserSettingsId = userSettingsId;
        UserId = userId;
        Theme = theme ?? AppTheme.Dark;
        AvatarBlob = avatarBlob;
        AvatarContentType = avatarContentType;
        Language = language;
    }

    public static UserSettings Create(
        UserId userId,
        AppTheme theme = AppTheme.Dark,
        byte[]? avatarBlob = null,
        string? avatarContentType = null
    ) => new(Guid.NewGuid(), userId, theme, avatarBlob, avatarContentType);

    public UserSettings WithAvatar(byte[]? blob, string? contentType) =>
        new(UserSettingsId, UserId, Theme, blob, contentType, Language);

    public UserSettings WithTheme(AppTheme theme) =>
        new(UserSettingsId, UserId, theme, AvatarBlob, AvatarContentType, Language);

    public UserSettings WithLanguage(string language) =>
        new(UserSettingsId, UserId, Theme, AvatarBlob, AvatarContentType, language);
}
