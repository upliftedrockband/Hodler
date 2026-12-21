using Hodler.ApiService;
using Hodler.ApiService.Deployment;
using Hodler.ApiService.Hubs;
using Hodler.ApiService.Market;
using Hodler.Application;
using Hodler.Application.Portfolios.Services.BitcoinBlockchain;
using Hodler.Domain.BitcoinNews.Ports;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Domain;
using Hodler.Domain.Portfolios.Services;
using Hodler.Integration.ExternalApis;
using Hodler.Integration.ExternalApis.BitcoinNews;
using Hodler.ServiceDefaults;
using Mapster;
using Microsoft.AspNetCore.HttpOverrides;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.AspNetCore.ResponseCompression;
using Microsoft.Extensions.DependencyInjection.Extensions;
using System.Net;
using System.Threading.RateLimiting;

// Container health checks: the runtime image has no curl, so templates run the app itself
// with --healthcheck, which probes /health on the local port and exits without starting a host.
if (HealthProbe.IsRequested(args))
    return await HealthProbe.RunAsync(Environment.GetEnvironmentVariable);

// Normalize the connection strings, port and signing secret that managed platforms inject
// before configuration is read, so every provider sees the same values as a self-hosted setup.
DeploymentEnvironment.Apply();

var builder = WebApplication.CreateBuilder(args);
builder.WebHost.ConfigureKestrel(options => options.AddServerHeader = false);

// Every documented deployment terminates TLS at a proxy (Render, DigitalOcean,
// Railway, compose) and forwards plain HTTP. Without this the request looks like
// HTTP, so HSTS is never sent and every client IP collapses to the proxy address,
// which also merges the per-address rate-limit partitions. ForwardLimit=1 trusts
// only the hop nearest to the app, so an attacker cannot prepend a fake address
// that survives a single proxy. Set ForwardedHeaders:Enabled=false when the API
// is reached directly, and list ForwardedHeaders:KnownProxies to pin the proxy.
var forwardedHeadersEnabled = builder.Configuration.GetValue("ForwardedHeaders:Enabled", true);
if (forwardedHeadersEnabled)
{
    builder.Services.Configure<ForwardedHeadersOptions>(options =>
    {
        options.ForwardedHeaders = ForwardedHeaders.XForwardedFor | ForwardedHeaders.XForwardedProto;
        options.ForwardLimit = 1;

        var configuredProxies = builder.Configuration
            .GetSection("ForwardedHeaders:KnownProxies")
            .Get<string[]>() ?? [];

        options.KnownProxies.Clear();
        options.KnownIPNetworks.Clear();

        foreach (var value in configuredProxies)
        {
            if (IPAddress.TryParse(value, out var address))
                options.KnownProxies.Add(address);
        }
    });
}

// Add service defaults & Aspire components.
builder.AddServiceDefaults();
TypeAdapterConfig.GlobalSettings.Scan(typeof(Program).Assembly);

// todo extend webappbuilder instead
// Hodler Service Layers.
builder.Services
    .AddDomain()
    .AddApplication()
    .AddExternalApis();

// Blockstream (or a self-hosted Esplora) is configurable so deployments can raise the
// import depth or remove the public API's rate limit.
builder.Services.AddScoped<IBitcoinBlockchainService>(serviceProvider =>
{
    var bitcoinSection = serviceProvider.GetRequiredService<IConfiguration>().GetSection("Bitcoin");

    return new BitcoinBlockchainService(
        serviceProvider.GetRequiredService<HttpClient>(),
        serviceProvider.GetRequiredService<ILogger<BitcoinBlockchainService>>(),
        serviceProvider.GetRequiredService<IHistoricalBitcoinPriceProvider>(),
        bitcoinSection["BlockstreamUrl"],
        bitcoinSection.GetValue(
            "MaxTransactionsPerAddress",
            BitcoinBlockchainService.DefaultMaxTransactionsPerAddress
        ),
        bitcoinSection.GetValue(
            "PageRequestIntervalMilliseconds",
            BitcoinBlockchainService.DefaultPageRequestIntervalMilliseconds
        )
    );
});

// Wallet connect imports every page of every address, so it is deliberately
// budgeted per user.
builder.Services.AddRateLimiter(options =>
{
    options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;

    options.AddPolicy(
        ServiceConstants.RateLimitWalletConnect,
        context =>
            RateLimitPartition.GetFixedWindowLimiter(
                context.User.Identity?.Name
                    ?? context.Connection.RemoteIpAddress?.ToString()
                    ?? "anonymous",
                _ => new FixedWindowRateLimiterOptions
                {
                    PermitLimit = 5,
                    Window = TimeSpan.FromMinutes(1),
                    QueueLimit = 0,
                }
            )
    );

    options.AddPolicy(
        ServiceConstants.RateLimitTwoFactor,
        context =>
            RateLimitPartition.GetFixedWindowLimiter(
                context.User.Identity?.Name
                    ?? context.Connection.RemoteIpAddress?.ToString()
                    ?? "anonymous",
                _ => new FixedWindowRateLimiterOptions
                {
                    PermitLimit = 10,
                    Window = TimeSpan.FromMinutes(1),
                    QueueLimit = 0,
                }
            )
    );

    // Anonymous endpoints cannot use the user name, so partition by client address.
    // Each policy has its own budget; the account lockout in the login handler adds
    // a second, per-account layer behind these limits.
    options.AddPolicy(
        ServiceConstants.RateLimitLogin,
        context =>
            RateLimitPartition.GetFixedWindowLimiter(
                ClientAddress(context),
                _ => new FixedWindowRateLimiterOptions
                {
                    PermitLimit = 10,
                    Window = TimeSpan.FromMinutes(1),
                    QueueLimit = 0,
                }
            )
    );

    options.AddPolicy(
        ServiceConstants.RateLimitRegister,
        context =>
            RateLimitPartition.GetFixedWindowLimiter(
                ClientAddress(context),
                _ => new FixedWindowRateLimiterOptions
                {
                    PermitLimit = 5,
                    Window = TimeSpan.FromHours(1),
                    QueueLimit = 0,
                }
            )
    );

    // The login screen asks once per visit whether sign-up is open.
    options.AddPolicy(
        ServiceConstants.RateLimitRegistrationStatus,
        context =>
            RateLimitPartition.GetFixedWindowLimiter(
                ClientAddress(context),
                _ => new FixedWindowRateLimiterOptions
                {
                    PermitLimit = 30,
                    Window = TimeSpan.FromMinutes(1),
                    QueueLimit = 0,
                }
            )
    );

    options.AddPolicy(
        ServiceConstants.RateLimitRefresh,
        context =>
            RateLimitPartition.GetFixedWindowLimiter(
                ClientAddress(context),
                _ => new FixedWindowRateLimiterOptions
                {
                    PermitLimit = 60,
                    Window = TimeSpan.FromMinutes(1),
                    QueueLimit = 0,
                }
            )
    );

    // Import and sync are authenticated but expensive: one import parses and
    // persists a whole file, and one sync can pull hundreds of thousands of
    // exchange ledger rows. Budget them per user.
    options.AddPolicy(
        ServiceConstants.RateLimitPortfolioImport,
        context =>
            RateLimitPartition.GetFixedWindowLimiter(
                AuthenticatedKey(context),
                _ => new FixedWindowRateLimiterOptions
                {
                    PermitLimit = 5,
                    Window = TimeSpan.FromMinutes(10),
                    QueueLimit = 0,
                }
            )
    );

    options.AddPolicy(
        ServiceConstants.RateLimitPortfolioExport,
        context =>
            RateLimitPartition.GetFixedWindowLimiter(
                AuthenticatedKey(context),
                _ => new FixedWindowRateLimiterOptions
                {
                    PermitLimit = 5,
                    Window = TimeSpan.FromMinutes(10),
                    QueueLimit = 0,
                }
            )
    );

    options.AddPolicy(
        ServiceConstants.RateLimitExchangeSync,
        context =>
            RateLimitPartition.GetFixedWindowLimiter(
                AuthenticatedKey(context),
                _ => new FixedWindowRateLimiterOptions
                {
                    PermitLimit = 3,
                    Window = TimeSpan.FromMinutes(1),
                    QueueLimit = 0,
                }
            )
    );

    // The public price route prices the landing's donation presets for anyone,
    // session or not. The reading is cached upstream for 20 seconds, so this
    // budget only needs to keep a single client from hammering the instance.
    options.AddPolicy(
        ServiceConstants.RateLimitMarketPrice,
        context =>
            RateLimitPartition.GetFixedWindowLimiter(
                ClientAddress(context),
                _ => new FixedWindowRateLimiterOptions
                {
                    PermitLimit = 30,
                    Window = TimeSpan.FromMinutes(1),
                    QueueLimit = 0,
                }
            )
    );
});

static string ClientAddress(HttpContext context) =>
    context.Connection.RemoteIpAddress?.ToString() ?? "anonymous";

static string AuthenticatedKey(HttpContext context) =>
    context.User.Identity?.Name ?? ClientAddress(context);

// Hodler Service Core
builder.Services
    .AddMediatR(cfg => { cfg.RegisterServicesFromAssembly(typeof(Program).Assembly); })
    .AddProblemDetails()
    .AddMvcCore()
    .AddApiExplorer();

// Hodler Service Infrastructure
// Redis is optional. Without a cache connection (single-container hosts such as
// PikaPods, small home servers) the process-local cache is used instead: every
// cache entry, login-attempt counter and 2FA challenge then lives in this one
// process, which is correct for a single instance and lost on restart.
if (string.IsNullOrWhiteSpace(builder.Configuration.GetConnectionString(ServiceConstants.RedisCache)))
{
    builder.Services.AddDistributedMemoryCache();
    Console.Error.WriteLine(
        "No Redis connection configured (ConnectionStrings__HodlerCache / REDIS_URL / CACHE_HOST); "
        + "using the in-memory cache. Run a single API instance in this mode."
    );
}
else
{
    builder.AddRedisDistributedCache(ServiceConstants.RedisCache);
}
builder.AddAuthentication();
builder.AddRepositories();
builder.AddSwagger();

// Bitcoin headlines are read from RSS feeds and cached; the refresh service owns
// the polling, so a page view never waits on a publisher.
builder.Services
    .AddOptions<BitcoinNewsOptions>()
    .BindConfiguration(BitcoinNewsOptions.SectionName)
    .ValidateDataAnnotations()
    .ValidateOnStart();

if (MarketFeeds.AreEnabled(builder.Configuration))
{
    builder.Services.AddHostedService<BitcoinNewsRefreshService>();
}
else
{
    // Market:ExternalFeedsEnabled=false: no RSS publisher or index is ever contacted.
    builder.Services.Replace(ServiceDescriptor.Singleton<IBitcoinNewsProvider, DisabledBitcoinNewsProvider>());
    builder.Services.Replace(ServiceDescriptor.Singleton<IMarketSentimentProvider, DisabledMarketSentimentProvider>());
}

// SignalR
builder.Services.AddSignalR();
builder.Services.AddResponseCompression(opts =>
{
    opts.MimeTypes = ResponseCompressionDefaults.MimeTypes.Concat(["application/octet-stream"]);
});
builder.Services.AddSingleton<IConnectedPortfolioTracker, ConnectedPortfolioTracker>();
builder.Services.AddSingleton<RealTimePortfolioTrackingService>();
builder.Services.AddSingleton<IPortfolioSummaryBroadcaster>(
    provider => provider.GetRequiredService<RealTimePortfolioTrackingService>());
builder.Services.AddHostedService(
    provider => provider.GetRequiredService<RealTimePortfolioTrackingService>());

var app = builder.Build();

// Must run before anything that reads the scheme or client address (HSTS,
// rate limiting, logging).
if (forwardedHeadersEnabled)
    app.UseForwardedHeaders();

// SignalR
app.UseResponseCompression();
// Configure the HTTP request pipeline.
app.UseExceptionHandler();

app.Use(
    async (context, next) =>
    {
        context.Response.Headers.Append("X-Content-Type-Options", "nosniff");
        context.Response.Headers.Append("X-Frame-Options", "DENY");
        context.Response.Headers.Append("Referrer-Policy", "no-referrer");
        context.Response.Headers.Append(
            "Permissions-Policy",
            "camera=(), microphone=(), geolocation=()"
        );

        // The API also serves the Flutter web shell. A CSP limits what an injected
        // script could load or exfiltrate to, and blocks framing/plugins outright.
        // Flutter's bootstrap and the optional CanvasKit CDN need inline/eval and
        // gstatic; everything else stays same-origin.
        context.Response.Headers.Append(
            "Content-Security-Policy",
            "default-src 'self'; base-uri 'self'; form-action 'self'; "
                + "frame-ancestors 'none'; object-src 'none'; "
                + "script-src 'self' 'unsafe-inline' 'unsafe-eval' 'wasm-unsafe-eval' https://www.gstatic.com; "
                + "style-src 'self' 'unsafe-inline'; "
                + "img-src 'self' data: blob:; "
                + "font-src 'self' data: https://www.gstatic.com; "
                + "connect-src 'self' https://www.gstatic.com; "
                + "worker-src 'self' blob:"
        );

        // Browsers only honour HSTS over HTTPS, so it is safe to send on plain
        // HTTP as well; this also covers a proxy that does not forward the
        // original scheme.
        context.Response.Headers.Append(
            "Strict-Transport-Security",
            "max-age=31536000; includeSubDomains"
        );

        if (context.Request.Path.StartsWithSegments("/api"))
            context.Response.Headers.Append("Cache-Control", "no-store");

        await next();
    }
);

// Serve Flutter web client static files from wwwroot
app.UseDefaultFiles();
app.UseStaticFiles();

// Swagger publishes the full route/DTO surface, so it is not exposed by
// default outside Development. A self-hoster can opt in explicitly with
// Swagger:Enabled=true (for example while debugging a deployment).
if (app.Environment.IsDevelopment() || app.Configuration.GetValue("Swagger:Enabled", false))
{
    app.UseSwagger();
    app.UseSwaggerUI(c =>
    {
        c.SwaggerEndpoint(
            "/swagger/v1/swagger.json",
            ServiceConstants.SwaggerDocumentName
        );
    });
}

app.UseCors(ServiceConstants.CorsPolicy);


app.MapDefaultEndpoints();
app.UseAuthentication();
app.UseAuthorization();
app.UseRateLimiter();
app.MapControllers();
app.MapHub<TrackPortfolioSummaryHub>("/hub/trackPortfolioSummary").RequireAuthorization();

// Unknown API routes must not fall through to the SPA shell: a 200 HTML response
// hides typos, lets a scanner map nonexistent endpoints, and would make a
// client-side router treat a bad call as success.
app.MapFallback("/api/{**path}", () => Results.NotFound());

// SPA fallback: serve index.html for non-API routes not matched by static files.
app.MapFallbackToFile("index.html");

app.Run();
return 0;