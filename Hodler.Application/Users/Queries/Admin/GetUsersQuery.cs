using Hodler.Application.Shared.Queries;
using Hodler.Domain.BitcoinPrices.Models;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using MediatR;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.Users.Queries.Admin;

/// <summary>Lists every account of the instance (administrators only).</summary>
public sealed record GetUsersQuery : IRequest<IReadOnlyList<ManagedUser>>;

public class GetUsersQueryHandler(
    IUserAdministrationRepository administrationRepository,
    ILogger<GetUsersQueryHandler> logger
) : QueryHandler<GetUsersQuery, IReadOnlyList<ManagedUser>>(logger)
{
    protected override Task<IReadOnlyList<ManagedUser>> HandleQueryAsync(
        GetUsersQuery request,
        CancellationToken cancellationToken
    ) => administrationRepository.ListUsersAsync(cancellationToken);
}

/// <summary>Current value of the optional market feeds switch.</summary>
public sealed record GetMarketFeedsQuery : IRequest<bool>;

public class GetMarketFeedsQueryHandler(MarketFeedsSwitch feedsSwitch)
    : IRequestHandler<GetMarketFeedsQuery, bool>
{
    public Task<bool> Handle(GetMarketFeedsQuery request, CancellationToken cancellationToken) =>
        Task.FromResult(feedsSwitch.IsEnabled);
}
