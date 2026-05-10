using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Services;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.UpdateAvatarUrl;

public class UpdateAvatarUrlCommandHandler(
    IProfileService profileService,
    ITransactionService transactionService,
    ILogger<UpdateAvatarUrlCommandHandler> logger
) : CommandHandler<UpdateAvatarUrlCommand, bool>(transactionService, logger)
{
    protected override async Task<bool> HandleCommandAsync(
        UpdateAvatarUrlCommand request,
        CancellationToken cancellationToken
    )
    {
        await profileService.ChangeUserAvatarAsync(request.UserId, request.AvatarUrl, cancellationToken);
        return true;
    }
}
