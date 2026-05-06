namespace Hodler.Application.Portfolios.Queries.ExportPortfolio;

public class ExportPortfolioResult
{
    public byte[] FileContent { get; }
    public string FileName { get; }
    public string ContentType { get; }

    public ExportPortfolioResult(byte[] fileContent, string fileName, string contentType)
    {
        FileContent = fileContent;
        FileName = fileName;
        ContentType = contentType;
    }
}
