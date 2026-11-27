using Hodler.Domain.Portfolios.Models.ConnectedExchanges;
using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Portfolios.Queries.ConnectedExchanges;

public record ConnectedExchangesQuery(UserId UserId)
    : IRequest<IReadOnlyCollection<ConnectedExchangeView>>;
