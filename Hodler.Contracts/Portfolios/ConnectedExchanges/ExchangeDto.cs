using Hodler.Domain.CryptoExchanges.Models;

namespace Hodler.Contracts.Portfolios.ConnectedExchanges;

public record ExchangeDto(
    Guid Id,
    CryptoExchangeName CryptoExchangeId,
    string Name,
    DateTimeOffset ConnectedSince,
    DateTimeOffset? LastSynced,
    string? MaskedApiKey = null
);