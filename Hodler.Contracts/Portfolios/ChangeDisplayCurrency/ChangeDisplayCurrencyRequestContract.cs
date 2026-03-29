using Hodler.Contracts.Shared;

namespace Hodler.Contracts.Portfolios.ChangeDisplayCurrency;

public class ChangeDisplayCurrencyRequestContract
{
    public FiatCurrency NewDisplayCurrency { get; set; }
}
