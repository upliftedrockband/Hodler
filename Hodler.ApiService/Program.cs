using Hodler.ApiService;
using Hodler.ApiService.Hubs;
using Hodler.Application;
using Hodler.Application.Portfolios.Services.BitcoinBlockchain;
using Hodler.Domain.BitcoinPrices.Ports;
using Hodler.Application.WalletConnect;
using Hodler.Domain;
using Hodler.Domain.Portfolios.Services;
using Hodler.Integration.ExternalApis;
using Hodler.ServiceDefaults;
using Mapster;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.AspNetCore.ResponseCompression;
using System.Threading.RateLimiting;

var builder = WebApplication.CreateBuilder(args);
builder.WebHost.ConfigureKestrel(options => options.AddServerHeader = false);

// Add service defaults & Aspire components.
builder.AddServiceDefaults();
TypeAdapterConfig.GlobalSettings.Scan(typeof(Program).Assembly);

// todo extend webappbuilder instead
// Hodler Service Layers.
builder.Services
    .AddDomain()
    .AddApplication()
    .AddExternalApis();

builder.Services.Configure<WalletConnectOptions>(
    builder.Configuration.GetSection(WalletConnectOptions.SectionName)
);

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
// budgeted per user. The public config endpoint is cheap but still limited per IP.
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
        ServiceConstants.RateLimitPublicConfig,
        context =>
            RateLimitPartition.GetFixedWindowLimiter(
                context.Connection.RemoteIpAddress?.ToString() ?? "anonymous",
                _ => new FixedWindowRateLimiterOptions
                {
                    PermitLimit = 60,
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
});

// Hodler Service Core
builder.Services
    .AddMediatR(cfg => { cfg.RegisterServicesFromAssembly(typeof(Program).Assembly); })
    .AddProblemDetails()
    .AddMvcCore()
    .AddApiExplorer();

// Hodler Service Infrastructure
builder.AddRedisDistributedCache(ServiceConstants.RedisCache);
builder.AddAuthentication();
builder.AddRepositories();
builder.AddSwagger();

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

        if (context.Request.IsHttps)
        {
            context.Response.Headers.Append(
                "Strict-Transport-Security",
                "max-age=31536000; includeSubDomains"
            );
        }

        if (context.Request.Path.StartsWithSegments("/api"))
            context.Response.Headers.Append("Cache-Control", "no-store");

        await next();
    }
);

// Serve Flutter web client static files from wwwroot
app.UseDefaultFiles();
app.UseStaticFiles();

app.UseSwagger();
app.UseSwaggerUI(c =>
{
    c.SwaggerEndpoint(
        "/swagger/v1/swagger.json",
        ServiceConstants.SwaggerDocumentName
    );
});

app.UseCors(ServiceConstants.CorsPolicyAllowAll);


app.MapDefaultEndpoints();
app.UseAuthentication();
app.UseAuthorization();
app.UseRateLimiter();
app.MapControllers();
app.MapHub<TrackPortfolioSummaryHub>("/hub/trackPortfolioSummary");

// SPA fallback: serve index.html for non-API routes not matched by static files.
app.MapFallbackToFile("index.html");

app.Run();