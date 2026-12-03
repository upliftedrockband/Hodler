using Hodler.Domain.Shared.Results;
using Hodler.Domain.Users.Models;
using MediatR;

namespace Hodler.Application.Portfolios.Commands.ImportPortfolio;

public class ImportPortfolioCommand : IRequest<IResult>
{
    public UserId UserId { get; }
    public string BackupContent { get; }
    public string? EncryptionKey { get; }

    public ImportPortfolioCommand(UserId userId, string backupContent, string? encryptionKey)
    {
        ArgumentNullException.ThrowIfNull(userId);
        ArgumentException.ThrowIfNullOrWhiteSpace(backupContent);

        UserId = userId;
        BackupContent = backupContent;
        EncryptionKey = encryptionKey;
    }
}
