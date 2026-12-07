namespace Hodler.Contracts.Portfolios.Export;

public class ExportPortfolioRequestContract
{
    public string? EncryptionKey { get; set; }
    public string? Format { get; set; }

    /// <summary>
    /// Required when <see cref="EncryptionKey"/> is empty. Exporting the full
    /// ledger in plain text is a deliberate choice, so the caller has to say so
    /// instead of receiving it by omission.
    /// </summary>
    public bool AcknowledgePlaintext { get; set; }
}
