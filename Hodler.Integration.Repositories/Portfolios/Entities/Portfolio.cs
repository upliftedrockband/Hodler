namespace Hodler.Integration.Repositories.Portfolios.Entities;

public class Portfolio : Entity
{
    public Guid PortfolioId { get; set; }
    public string UserId { get; set; } = null!;
    public int DisplayCurrency { get; set; }
    public int TaxExemptionMinimumHoldingPeriod { get; set; }

    public virtual ICollection<ManualTransaction> ManualTransactions { get; set; } = new List<ManualTransaction>();
    public virtual ICollection<BitcoinWallet> BitcoinWallets { get; set; } = new List<BitcoinWallet>();
    public virtual ICollection<ConnectedExchange> ConnectedExchanges { get; set; } = new List<ConnectedExchange>();
}