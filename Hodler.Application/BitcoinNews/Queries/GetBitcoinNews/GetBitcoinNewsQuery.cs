using Hodler.Domain.BitcoinNews.Models;
using MediatR;

namespace Hodler.Application.BitcoinNews.Queries.GetBitcoinNews;

/// <summary>Asks for the latest merged headlines from the Bitcoin feeds.</summary>
public class GetBitcoinNewsQuery : IRequest<IReadOnlyList<BitcoinNewsArticle>>
{
}
