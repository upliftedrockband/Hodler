using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Hodler.Domain.Users.Services;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.UploadAvatar;

public class UploadAvatarCommandHandler(
    IProfileService profileService,
    IAvatarStorage avatarStorage,
    ITransactionService transactionService,
    ILogger<UploadAvatarCommandHandler> logger
) : CommandHandler<UploadAvatarCommand, UserProfile>(transactionService, logger)
{
    protected override async Task<UserProfile> HandleCommandAsync(
        UploadAvatarCommand request,
        CancellationToken cancellationToken
    )
    {
        var avatarUrl = await avatarStorage.SaveAvatarAsync(request.Avatar, request.UserId, cancellationToken);

        var currentProfile = await profileService.GetProfileAsync(request.UserId, cancellationToken);
        if (currentProfile.AvatarUrl is not null)
            await avatarStorage.DeleteAvatarAsync(currentProfile.AvatarUrl, cancellationToken);

        await profileService.ChangeUserAvatarAsync(request.UserId, avatarUrl, cancellationToken);

        return await profileService.GetProfileAsync(request.UserId, cancellationToken);
    }
}
