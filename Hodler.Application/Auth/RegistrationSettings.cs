using Hodler.Domain.Users.Models;

namespace Hodler.Application.Auth;

/// <summary>
/// Configuration for account sign-up (<c>Registration:Mode</c>, or <c>REGISTRATION_MODE</c>).
/// </summary>
public class RegistrationSettings
{
    public const string SectionName = "Registration";

    /// <summary>
    /// <see cref="RegistrationMode.Open"/> by default so existing deployments keep their
    /// behaviour; packaged installs set <see cref="RegistrationMode.FirstUserOnly"/>.
    /// </summary>
    public RegistrationMode Mode { get; set; } = RegistrationMode.Open;
}
