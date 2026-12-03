using System.Net.Mime;

namespace Hodler.Application.Portfolios.Backup;

internal static class PortfolioBackupConstants
{
    public const string Version = "1.0";
    public const string FileName = "portfolio-backup.json";
    public const string MediaType = MediaTypeNames.Application.Json;
}
