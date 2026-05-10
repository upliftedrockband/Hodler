namespace Hodler.Domain.Users.Models;

public sealed class DisplayName
{
    private const int MaxLength = 100;
    public string Value { get; }

    public DisplayName(string value)
    {
        ArgumentNullException.ThrowIfNull(value);

        var trimmed = value.Trim();
        if (string.IsNullOrWhiteSpace(trimmed))
            throw new ArgumentException("Display name cannot be empty or whitespace.", nameof(value));
        if (trimmed.Length > MaxLength)
            throw new ArgumentException($"Display name cannot exceed {MaxLength} characters.", nameof(value));

        Value = trimmed;
    }

    public static DisplayName DefaultFromEmail(Email email)
    {
        ArgumentNullException.ThrowIfNull(email);
        var localPart = email.Value.Split('@')[0];
        return new DisplayName(localPart);
    }

    public override string ToString() => Value;

    public static implicit operator string(DisplayName displayName) => displayName.Value;
}
