using Hodler.Domain.Users.Models;

namespace Hodler.Application.Users.Services;

/// <summary>
/// Shared service for issuing a new access/refresh token pair for a given user.
/// Used by Register, Login, and RefreshToken command handlers to eliminate duplication.
/// </summary>
public interface IAuthTokenIssuer
{
    Task<AuthTokens> IssueTokensAsync(AuthUserData user, CancellationToken cancellationToken = default);
}
