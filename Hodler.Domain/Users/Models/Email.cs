using System.Net.Mail;

namespace Hodler.Domain.Users.Models;

public sealed class Email
{
    public string Value { get; }

    public Email(string value)
    {
        ArgumentNullException.ThrowIfNull(value);
        var addr = new MailAddress(value);
        Value = addr.Address;
    }

    public override string ToString() => Value;

    public static implicit operator string(Email email) => email.Value;
}
