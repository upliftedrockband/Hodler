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
    public DateTimeOffset? LastSyncFailedAt { get; set; }
    public string? LastSyncFailureCode { get; set; }
    public DateTimeOffset? SyncRequestedAt { get; set; }
    public decimal Balance { get; set; }
    public bool TreatTransactionsAsInvestments { get; set; }
    public string AvatarIcon { get; set; } = null!;
    public string AvatarColor { get; set; } = null!;

    /// <summary>
    /// The wallet brand's mark (<c>brand:ledger</c>, ...) captured at connect time, kept so the
    /// original logo can be restored after the user picks a custom avatar.
    /// </summary>
    public string? Brand { get; set; }

    public virtual Portfolio Portfolio { get; set; } = null!;
    public virtual ICollection<BlockchainTransaction> BlockchainTransactions { get; set; } = null!;
}