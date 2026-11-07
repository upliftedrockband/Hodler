using Hodler.Domain.Shared.Failures;

namespace Hodler.Domain.Portfolios.Failures;

public class InvalidTaxExemptionPeriodFailure : Failure
{
    public int TaxExemptionMinimumHoldingPeriod { get; }

    public InvalidTaxExemptionPeriodFailure(int taxExemptionMinimumHoldingPeriod)
    {
        TaxExemptionMinimumHoldingPeriod = taxExemptionMinimumHoldingPeriod;
    }
}
