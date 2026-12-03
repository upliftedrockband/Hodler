 using Hodler.Application.Shared.Queries;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Commands.TwoFactor;

public class GetTwoFactorStatusQueryHandler(
    IUserAuthRepository userAuthRepository,
    ILogger<GetTwoFactorStatusQueryHandler> logger
) : QueryHandler<GetTwoFactorStatusQuery, TwoFactorState>(logger)
{
    protected override Task<TwoFactorState> HandleQueryAsync(
        GetTwoFactorStatusQuery request,
        CancellationToken cancellationToken
    ) => userAuthRepository.GetTwoFactorStateAsync(request.UserId, cancellationToken);
}