namespace Hodler.Domain.Users.Exceptions;

/// <summary>
/// Thrown when user authentication fails (invalid credentials or invalid/expired token).
/// </summary>
public class AuthenticationException(string message) : Exception(message);
