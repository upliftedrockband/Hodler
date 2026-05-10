using Hodler.Application.Shared.Commands;
using Hodler.Domain.Shared.Events;
using Hodler.Domain.Users.Services;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.UpdateProfile;

public class UpdateProfileCommandHandler(
    IProfileService profileService,
    ITransactionService transactionService,
    ILogger<UpdateProfileCommandHandler> logger
) : CommandHandler<UpdateProfileCommand, bool>(transactionService, logger)
{
    protected override async Task<bool> HandleCommandAsync(
        UpdateProfileCommand request,
        CancellationToken cancellationToken
    )
    {
        if (request.DisplayName is null)
            return false;

        await profileService.ModifyDisplayNameAsync(request.UserId, request.DisplayName, cancellationToken);
        return true;
    }
}
