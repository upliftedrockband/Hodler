namespace Hodler.Domain.Portfolios.Models.ConnectedExchanges;

public record ConnectedExchangeId(Guid Value)
{
    public static ConnectedExchangeId Empty => new(Guid.Empty);

    public override string ToString() => Value.ToString();
}