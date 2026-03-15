namespace Hodler.Domain.Users.Models;

public class UserSettings
{
    public Guid UserSettingsId { get; }
    public UserId UserId { get; }
    public AppTheme Theme { get; }

    public UserSettings(
        Guid userSettingsId,
        UserId userId,
        AppTheme? theme = null
    )
    {
        ArgumentNullException.ThrowIfNull(userId);

        UserSettingsId = userSettingsId;
        UserId = userId;
        Theme = theme ?? AppTheme.Dark;
    }

    public static UserSettings Create(UserId userId, AppTheme theme = AppTheme.Dark) => new(Guid.NewGuid(), userId, theme);
}