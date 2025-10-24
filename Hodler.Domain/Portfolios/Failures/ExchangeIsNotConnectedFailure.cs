using Hodler.Domain.CryptoExchanges.Models;
using Hodler.Domain.Shared.Failures;

namespace Hodler.Domain.Portfolios.Failures;

public class ExchangeIsNotConnectedFailure : Failure
{
    public CryptoExchangeName ExchangeName { get; }

    public ExchangeIsNotConnectedFailure(CryptoExchangeName exchangeName)
    {
        ExchangeName = exchangeName;
    }
}
