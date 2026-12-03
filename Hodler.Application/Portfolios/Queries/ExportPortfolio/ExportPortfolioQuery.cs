using Hodler.Domain.Shared.Models;
using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Portfolios.Queries.ExportPortfolio;

public class ExportPortfolioQuery(UserId userId, string? encryptionKey, ExportFormat format = ExportFormat.Json)
    : IRequest<ExportPortfolioResult>
{
    public UserId UserId { get; } = userId;
    public string? EncryptionKey { get; } = encryptionKey;
    public ExportFormat Format { get; } = format;
}
