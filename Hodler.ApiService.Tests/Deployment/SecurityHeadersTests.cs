using Hodler.ApiService.Deployment;
using Microsoft.AspNetCore.Http;

namespace Hodler.ApiService.Tests.Deployment;

public class SecurityHeadersTests
{
    [Fact]
    public void Apply_OnPlainHttpOmitsHstsAndDisallowsThirdPartyCdn()
    {
        var context = new DefaultHttpContext();
        context.Request.Scheme = "http";
        context.Request.Path = "/";

        SecurityHeaders.Apply(context);

        Assert.False(context.Response.Headers.ContainsKey("Strict-Transport-Security"));
        var csp = context.Response.Headers.ContentSecurityPolicy.ToString();
        Assert.DoesNotContain("gstatic", csp);
        Assert.DoesNotContain("https://", csp);
        Assert.Contains("default-src 'self'", csp);
        Assert.Equal("nosniff", context.Response.Headers.XContentTypeOptions.ToString());
        Assert.Equal("DENY", context.Response.Headers.XFrameOptions.ToString());
        Assert.Equal("no-referrer", context.Response.Headers["Referrer-Policy"].ToString());
    }

    [Fact]
    public void Apply_OnHttpsSetsHstsWithoutIncludeSubDomains()
    {
        var context = new DefaultHttpContext();
        context.Request.Scheme = "https";
        context.Request.Path = "/";

        SecurityHeaders.Apply(context);

        Assert.Equal(
            "max-age=31536000",
            context.Response.Headers.StrictTransportSecurity.ToString()
        );
        Assert.DoesNotContain(
            "includeSubDomains",
            context.Response.Headers.StrictTransportSecurity.ToString()
        );
    }

    [Fact]
    public void Apply_DisablesCachingOnlyForApiRoutes()
    {
        var apiContext = new DefaultHttpContext();
        apiContext.Request.Path = "/api/Portfolio/Wallets";
        SecurityHeaders.Apply(apiContext);
        Assert.Equal("no-store", apiContext.Response.Headers.CacheControl.ToString());

        var pageContext = new DefaultHttpContext();
        pageContext.Request.Path = "/dashboard";
        SecurityHeaders.Apply(pageContext);
        Assert.False(pageContext.Response.Headers.ContainsKey("Cache-Control"));
    }
}
