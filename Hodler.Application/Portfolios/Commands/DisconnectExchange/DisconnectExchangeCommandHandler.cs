using Hodler.Domain.Portfolios.Failures;
using Hodler.Domain.Portfolios.Ports.Repositories;
using Hodler.Domain.Shared.Results;
using MediatR;
using Microsoft.Extensions.DependencyInjection;

namespace Hodler.Application.Portfolios.Commands.DisconnectExchange;

public class DisconnectExchangeCommandHandler(IServiceScopeFactory serviceScopeFactory)
    : IRequestHandler<DisconnectExchangeCommand, IResult>
{
    public async Task<IResult> Handle(DisconnectExchangeCommand command, CancellationToken cancellationToken)
    {
        using var scope = serviceScopeFactory.CreateScope();
        var portfolioRepository = scope.ServiceProvider.GetRequiredService<IPortfolioRepository>();

        var portfolio = await portfolioRepository.FindByAsync(command.UserId, cancellationToken);

        if (portfolio == null)
            return new FailureResult(new NoPortfolioFoundForUserFailure(command.UserId));

        var result = portfolio.DisconnectExchange(command.ExchangeName, command.RemoveTransactions);

        if (result.IsSuccess)
            await portfolioRepository.StoreAsync(portfolio, cancellationToken);

        return result;
    }
}
