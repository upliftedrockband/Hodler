namespace Hodler.Integration.Repositories.Portfolios.Entities;

public class BitcoinWallet : Entity
{
    public Guid BitcoinWalletId { get; set; }
    public Guid PortfolioId { get; set; }
    public List<string> Addresses { get; set; } = [];
    public string? Descriptor { get; set; }
    public string WalletName { get; set; } = null!;
    public int Network { get; set; }
    public DateTimeOffset ConnectedDate { get; set; }
    public DateTimeOffset? LastSynced { get; set; }
    public decimal Balance { get; set; }
    public bool TreatTransactionsAsInvestments { get; set; }
    public string AvatarIcon { get; set; } = null!;
    public string AvatarColor { get; set; } = null!;

    public virtual Portfolio Portfolio { get; set; } = null!;
    public virtual ICollection<BlockchainTransaction> BlockchainTransactions { get; set; } = null!;
}