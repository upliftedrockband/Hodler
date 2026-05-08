namespace Hodler.Application.Portfolios.Backup;

/// <summary>
/// Represents a portfolio backup file ready for download.
/// </summary>
public record PortfolioBackupFile(byte[] Content, string Name, string MediaType);
