namespace Hodler.Contracts.Portfolios.Export;

public class ExportPortfolioRequestContract
{
    public string? EncryptionKey { get; set; }
    public string? Format { get; set; }
}
