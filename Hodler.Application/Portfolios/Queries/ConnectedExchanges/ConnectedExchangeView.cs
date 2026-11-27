using Hodler.Domain.Portfolios.Models.ConnectedExchanges;

namespace Hodler.Application.Portfolios.Queries.ConnectedExchanges;

/// <summary>
/// A connected exchange together with the pseudonymous form of the API key
/// used to sync it. The full key never leaves the server.
/// </summary>
public sealed record ConnectedExchangeView(
    IConnectedExchange Exchange,
    string? MaskedApiKey
);
