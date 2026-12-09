using Hodler.Domain.Shared.Failures;

namespace Hodler.Domain.CryptoExchanges.Failures;

/// <summary>
/// Raised when an exchange is known to Hodler but its trade history cannot be
/// imported. The exchange stays in the catalog so stored credentials still
/// resolve, but connecting it is refused instead of importing nothing.
/// </summary>
public class CryptoExchangeNotSupportedFailure : Failure
{
    public string ExchangeName { get; }

    public CryptoExchangeNotSupportedFailure(string exchangeName)
    {
        ExchangeName = exchangeName;
    }
}
