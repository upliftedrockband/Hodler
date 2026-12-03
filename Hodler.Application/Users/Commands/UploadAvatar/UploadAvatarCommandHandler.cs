using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Services;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.UploadAvatar;

public class UploadAvatarCommandHandler(
    IProfileService profileService,
    ITransactionService transactionService,
    ILogger<UploadAvatarCommandHandler> logger
) : CommandHandler<UploadAvatarCommand, UserProfile>(transactionService, logger)
{
    protected override async Task<UserProfile> HandleCommandAsync(
        UploadAvatarCommand request,
        CancellationToken cancellationToken
    )
    {
        var blob = request.Avatar.Content.ToArray();
        var contentType = request.Avatar.Extension.ToImageMediaType();

        await profileService.SetAvatarAsync(request.UserId, blob, contentType, cancellationToken);

        return await profileService.GetProfileAsync(request.UserId, cancellationToken);
    }
}
