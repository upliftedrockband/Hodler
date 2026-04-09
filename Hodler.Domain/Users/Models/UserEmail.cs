using System.Text.RegularExpressions;

namespace Hodler.Domain.Users.Models;

/// <summary>
/// Typed value object representing a valid user email address.
/// </summary>
public sealed partial class UserEmail
{
    public string Value { get; }

    public UserEmail(string value)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(value, nameof(value));

        if (!EmailRegex().IsMatch(value))
            throw new ArgumentException($"'{value}' is not a valid email address.", nameof(value));

        Value = value.Trim().ToLowerInvariant();
    }

    // RFC 5321-aligned: local@domain.tld — disallows consecutive dots in domain and leading/trailing dots
    [GeneratedRegex(@"^[^@\s]+@[A-Za-z0-9]([A-Za-z0-9\-]{0,61}[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9\-]{0,61}[A-Za-z0-9])?)+$")]
    private static partial Regex EmailRegex();

    public override string ToString() => Value;
    public override bool Equals(object? obj) => obj is UserEmail other && Value == other.Value;
    public override int GetHashCode() => Value.GetHashCode();
}
