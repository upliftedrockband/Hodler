namespace Hodler.ApiService;

public static class ServiceConstants
{
    public const string SwaggerDocumentName = "Hodler API v1";
    public const string ApiVersion = "1.0.0";
    public const string ApiVersionShort = "v1";
    public const string RedisCache = "cache";
    public const string Title = "Hodler.Api";
    public const string CorsPolicyAllowAll = "AllowAll";
    public const string DatabaseName = "hodler-db";

    // Auth: client-type detection
    public const string ClientTypeHeader = "X-Client-Type";
    public const string MobileClientType = "mobile";

    // Auth: cookie names
    public const string AccessTokenCookie = "jwt";
    public const string RefreshTokenCookie = "refresh_token";

    // Password policy
    public const int PasswordMinLength = 8;
    public const bool PasswordRequireNonAlphanumeric = true;
    public const bool PasswordRequireUppercase = true;
}