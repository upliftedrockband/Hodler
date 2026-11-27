using Hodler.Domain.Shared.Models;
using Hodler.Domain.Shared.Results;
using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Portfolios.Commands.ChangeDisplayCurrency;

public class ChangeDisplayCurrencyCommand : IRequest<IResult<bool>>
{
    public UserId UserId { get; }
    public FiatCurrency FiatCurrency { get; }

    public ChangeDisplayCurrencyCommand(UserId userId, FiatCurrency fiatCurrency)
    {
        ArgumentNullException.ThrowIfNull(userId);
        ArgumentNullException.ThrowIfNull(fiatCurrency);

        UserId = userId;
        FiatCurrency = fiatCurrency;
    }
}
