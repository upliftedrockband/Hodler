namespace Hodler.Contracts.Users.Authentication;

public class RefreshTokenRequest
{
    /// <summary>
    /// The refresh token. Required for mobile clients.
    /// Web clients provide the refresh token via HttpOnly cookie.
    /// </summary>
    public string? RefreshToken { get; set; }

    /// <summary>
    /// The expired access token. Used to identify the user for mobile clients.
    /// </summary>
    public string? AccessToken { get; set; }
}
