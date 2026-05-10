namespace Hodler.Domain.Users.Models;

public sealed class DisplayName
{
    public const int MaxLength = 100;
    public string Value { get; }

    public DisplayName(string? value)
    {
        if (string.IsNullOrWhiteSpace(value))
            throw new ArgumentException("Display name cannot be empty or whitespace.", nameof(value));

        var trimmed = value.Trim();
        if (trimmed.Length > MaxLength)
            throw new ArgumentException($"Display name cannot exceed {MaxLength} characters.", nameof(value));

        Value = trimmed;
    }

    public override string ToString() => Value;

    public static implicit operator string(DisplayName displayName) => displayName.Value;
}
