using Hodler.Application.Shared.Queries;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Services;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Queries.GetProfile;

public class ProfileQueryHandler(IServiceScopeFactory serviceScopeFactory, ILogger<ProfileQueryHandler> logger)
    : QueryHandler<ProfileQuery, UserProfile>(logger)
{
    protected override async Task<UserProfile> HandleQueryAsync(
        ProfileQuery request,
        CancellationToken cancellationToken
    )
    {
        ArgumentNullException.ThrowIfNull(request);

        using var scope = serviceScopeFactory.CreateScope();
        var profileService = scope.ServiceProvider.GetRequiredService<IProfileService>();

        return await profileService.GetProfileAsync(request.UserId, cancellationToken);
    }
}
