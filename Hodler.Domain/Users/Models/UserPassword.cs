namespace Hodler.Domain.Users.Models;

/// <summary>
/// Typed value object representing a user-supplied password (plaintext, pre-hashing).
/// Enforces minimum length defined in <see cref="AuthConfiguration"/>;
/// further strength requirements are delegated to the identity provider.
/// </summary>
public sealed class UserPassword
{
    public string Value { get; }

    public UserPassword(string value)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(value, nameof(value));

        if (value.Length < AuthConfiguration.PasswordMinLength)
            throw new ArgumentException(
                $"Password must be at least {AuthConfiguration.PasswordMinLength} characters.", nameof(value));

        Value = value;
    }

    public override string ToString() => new string('*', Value.Length);
    public override bool Equals(object? obj) => obj is UserPassword other && Value == other.Value;
    public override int GetHashCode() => Value.GetHashCode();
}
