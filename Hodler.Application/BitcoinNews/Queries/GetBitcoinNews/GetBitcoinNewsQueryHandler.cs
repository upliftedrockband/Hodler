using Hodler.Application.Shared.Queries;
using Hodler.Domain.BitcoinNews.Models;
using Hodler.Domain.BitcoinNews.Ports;
using Microsoft.Extensions.Logging;

namespace Hodler.Application.BitcoinNews.Queries.GetBitcoinNews;

/// <summary>
/// Reads the merged Bitcoin headlines the provider caches. The provider returns
/// an empty list when no feed is reachable, so the card shows an empty state
/// instead of the insights page failing.
/// </summary>
public class GetBitcoinNewsQueryHandler(
    IBitcoinNewsProvider provider,
    ILogger<GetBitcoinNewsQueryHandler> logger
) : QueryHandler<GetBitcoinNewsQuery, IReadOnlyList<BitcoinNewsArticle>>(logger)
{
    protected override Task<IReadOnlyList<BitcoinNewsArticle>> HandleQueryAsync(
        GetBitcoinNewsQuery request,
        CancellationToken cancellationToken
    ) => provider.GetLatestAsync(cancellationToken);
}
