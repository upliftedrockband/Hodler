using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Shared.Results;
using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Portfolios.Commands.DisconnectExchange;

public record DisconnectExchangeCommand(UserId UserId, CryptoExchangeName ExchangeName, bool RemoveTransactions = false) : IRequest<IResult>;
