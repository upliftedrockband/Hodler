namespace Hodler.ApiService.Deployment;

/// <summary>
/// Response hardening headers for the API and the embedded Flutter web client.
/// </summary>
public static class SecurityHeaders
{
    // The Flutter web shell needs inline/eval script (bootstrap and CanvasKit), but no
    // third-party CDN is allowed: the client is built with --no-web-resources-cdn.
    public const string ContentSecurityPolicy =
        "default-src 'self'; base-uri 'self'; form-action 'self'; "
        + "frame-ancestors 'none'; object-src 'none'; "
        + "script-src 'self' 'unsafe-inline' 'unsafe-eval' 'wasm-unsafe-eval'; "
        + "style-src 'self' 'unsafe-inline'; "
        + "img-src 'self' data: blob:; "
        + "font-src 'self' data:; "
        + "connect-src 'self'; "
        + "worker-src 'self' blob:";

    // HSTS is only sent over HTTPS. includeSubDomains is deliberately omitted so
    // an instance on one hostname cannot force sibling subdomains to HTTPS.
    public const string StrictTransportSecurity = "max-age=31536000";

    public static void Apply(HttpContext context)
    {
        ArgumentNullException.ThrowIfNull(context);

        var headers = context.Response.Headers;
        headers["X-Content-Type-Options"] = "nosniff";
        headers["X-Frame-Options"] = "DENY";
        headers["Referrer-Policy"] = "no-referrer";
        headers["Permissions-Policy"] = "camera=(), microphone=(), geolocation=()";
        headers["Content-Security-Policy"] = ContentSecurityPolicy;

        if (context.Request.IsHttps)
            headers["Strict-Transport-Security"] = StrictTransportSecurity;

        if (context.Request.Path.StartsWithSegments("/api"))
            headers["Cache-Control"] = "no-store";
    }
}
