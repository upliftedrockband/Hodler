using System.Security.Cryptography;
using System.Text;

namespace Hodler.Application.Users.Commands;

/// <summary>
/// Shared cryptographic helpers used across auth command handlers.
/// </summary>
internal static class AuthTokenHelper
{
    /// <summary>Returns the SHA-256 hex digest of the raw token value for secure storage.</summary>
    internal static string HashToken(string token)
    {
        var bytes = SHA256.HashData(Encoding.UTF8.GetBytes(token));
        return Convert.ToHexString(bytes);
    }

    /// <summary>
    /// Performs a constant-time comparison of the incoming raw token against its stored hash
    /// to prevent timing-based side-channel attacks.
    /// </summary>
    internal static bool VerifyToken(string incomingToken, string storedHash)
    {
        var computedHash = Encoding.UTF8.GetBytes(HashToken(incomingToken));
        var expectedHash = Encoding.UTF8.GetBytes(storedHash);
        return CryptographicOperations.FixedTimeEquals(computedHash, expectedHash);
    }
}
