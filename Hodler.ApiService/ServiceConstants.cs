namespace Hodler.ApiService;

public static class ServiceConstants
{
    public const string SwaggerDocumentName = "Hodler API v1";
    public const string ApiVersion = "1.2.2";
    public const string ApiVersionShort = "v1";
    // Configuration keys must be valid shell identifiers. The image no longer
    // starts through a shell, but a hyphenated variable name is still dropped
    // by any /bin/sh entrypoint that wraps the app, so keep these names safe.
    public const string RedisCache = "HodlerCache";
    public const string Title = "Hodler.Api";
    public const string CorsPolicy = "HodlerCors";
    public const string DatabaseName = "HodlerDb";
    public const string RateLimitWalletConnect = "wallet-connect";
    public const string RateLimitWalletSync = "wallet-sync";
    public const string RateLimitTwoFactor = "two-factor";
    public const string RateLimitLogin = "login";
    public const string RateLimitRegister = "register";
    public const string RateLimitRegistrationStatus = "registration-status";
    public const string RateLimitRefresh = "refresh";
    public const string RateLimitPasswordChange = "password-change";
    public const string RateLimitAccountDelete = "account-delete";
    public const string RateLimitPortfolioImport = "portfolio-import";
    public const string RateLimitPortfolioExport = "portfolio-export";
    public const string RateLimitExchangeSync = "exchange-sync";
    public const string RateLimitMarketPrice = "market-price";
}
