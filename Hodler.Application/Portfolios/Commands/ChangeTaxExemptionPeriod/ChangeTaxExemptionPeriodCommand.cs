using Hodler.Domain.Shared.Results;
using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Portfolios.Commands.ChangeTaxExemptionPeriod;

public class ChangeTaxExemptionPeriodCommand : IRequest<IResult>
{
    public UserId UserId { get; }
    public int NewHoldingPeriodInYears { get; }

    public ChangeTaxExemptionPeriodCommand(UserId userId, int newHoldingPeriodInYears)
    {
        ArgumentNullException.ThrowIfNull(userId);

        UserId = userId;
        NewHoldingPeriodInYears = newHoldingPeriodInYears;
    }
}
