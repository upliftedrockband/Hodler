using Hodler.Application.Auth;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Options;

namespace Hodler.Application.Users.Services;

/// <summary>
/// Resolves the configured <see cref="RegistrationMode"/> against the accounts that exist.
/// </summary>
public interface IRegistrationStatusProvider
{
    Task<RegistrationStatus> GetAsync(CancellationToken cancellationToken);
}

public class RegistrationStatusProvider(
    IUserRegistry userRegistry,
    IOptions<RegistrationSettings> settings
) : IRegistrationStatusProvider
{
    public async Task<RegistrationStatus> GetAsync(CancellationToken cancellationToken)
    {
        var mode = settings.Value.Mode;

        // Open and Closed do not depend on the accounts, so skip the query.
        var anyUserExists = mode == RegistrationMode.FirstUserOnly
                            && await userRegistry.AnyUserExistsAsync(cancellationToken);

        return RegistrationStatus.For(mode, anyUserExists);
    }
}
