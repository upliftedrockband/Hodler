namespace Hodler.Application.Portfolios.Backup;

/// <summary>
/// Represents the portfolio backup file format.
/// When <see cref="Encrypted"/> is false, <see cref="ExportedAt"/> and <see cref="Transactions"/> are populated.
/// When <see cref="Encrypted"/> is true, <see cref="EncryptedData"/> contains the AES-256-CBC encrypted transactions JSON.
/// </summary>
public class PortfolioBackup
{
    public string Version { get; set; } = "1.0";
    public bool Encrypted { get; set; }
    public DateTimeOffset? ExportedAt { get; set; }
    public List<BackupTransactionDto>? Transactions { get; set; }
    public string? EncryptedData { get; set; }
}
