using Hodler.Integration.Repositories;
using Hodler.Integration.Repositories.BitcoinPrices.Context;
using Hodler.Integration.Repositories.Outbox.Context;
using Hodler.Integration.Repositories.Portfolios.Context;
using Hodler.Integration.Repositories.Users.Context;
using Hodler.Integration.Repositories.Users.Entities;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.OpenApi.Models;
using Npgsql;

namespace Hodler.ApiService;

public static class WebApplicationBuilderExtensions
{
    public static WebApplicationBuilder AddAuthentication(
        this WebApplicationBuilder builder
    )
    {
        var env = builder.Services
            .BuildServiceProvider()
            .GetService<IWebHostEnvironment>();

        builder.Services
            .AddAuthentication(options =>
            {
                options.DefaultAuthenticateScheme = IdentityConstants.BearerScheme;
                options.DefaultChallengeScheme = IdentityConstants.BearerScheme;
            })
            .AddCookie(
                IdentityConstants.BearerScheme,
                options =>
                {
                    options.Cookie.SameSite = SameSiteMode.None;
                    options.Cookie.HttpOnly = true;
                    options.Cookie.SecurePolicy = env!.IsDevelopment()
                        ? CookieSecurePolicy.SameAsRequest // Allow HTTP in dev
                        : CookieSecurePolicy.Always; // Require HTTPS in prod
                    options.ExpireTimeSpan = TimeSpan.FromMinutes(60);
                    options.SlidingExpiration = true;

                    options.Events.OnRedirectToLogin = context =>
                    {
                        // Return 401 instead of redirecting to login page
                        context.Response.StatusCode = 401;
                        return Task.CompletedTask;
                    };

                    options.Events.OnRedirectToAccessDenied = context =>
                    {
                        // Return 403 instead of redirecting to access denied page
                        context.Response.StatusCode = 403;
                        return Task.CompletedTask;
                    };

                    options.Cookie.Name = ".AspNetCore.Identity.Application";
                    options.Cookie.Path = "/";
                });

        builder.Services.AddAuthorizationBuilder();

        builder.Services.AddCors(options =>
        {
            options.AddPolicy(
                ServiceConstants.CorsPolicyAllowAll,
                policy =>
                {
                    policy
                        .AllowAnyMethod()
                        .AllowAnyHeader()
                        .AllowCredentials(); // cookies

                    var domainName = builder.Configuration["DOMAIN_NAME"] ?? "localhost";
                    if (env!.IsDevelopment())
                    {
                        policy.SetIsOriginAllowed(origin =>
                            origin.StartsWith($"http://{domainName}:")
                            || origin.StartsWith($"https://{domainName}:")
                            || origin.StartsWith("http://127.0.0.1:")
                            || origin.StartsWith("https://127.0.0.1:")
                            || origin.StartsWith("http://10.0.2.2:"));
                    }
                    else
                    {
                        // Production: read from the DOMAIN_NAME env var set in docker-compose.
                        // Allows both https and http so plain-HTTP reverse-proxy setups also work.
                        if (!string.IsNullOrEmpty(domainName))
                        {
                            policy.WithOrigins(
                                $"https://{domainName}",
                                $"http://{domainName}"
                            );
                        }
                    }
                });
        });

        builder.Services
            .AddIdentityCore<User>()
            .AddEntityFrameworkStores<UserDbContext>()
            .AddDefaultTokenProviders()
            .AddApiEndpoints();

        return builder;
    }

    public static WebApplicationBuilder AddRepositories(
        this WebApplicationBuilder builder
    )
    {
        // Aspire-compatible data source — registers health checks, tracing and metrics
        builder.Services.AddNpgsqlDataSource(
            builder.Configuration.GetConnectionString(ServiceConstants.DatabaseName)
            ?? throw new InvalidOperationException(
                $"Connection string '{ServiceConstants.DatabaseName}' not found."));

        // One open NpgsqlConnection per scope, shared by ALL DbContexts so they can all be
        // enlisted in the same database transaction via HodlerTransactionService.
        // OpenConnection() is synchronous but returns immediately from the pool in practice.
        // The connection is opened here in DI (not lazily inside BeginTransactionAsync).
        builder.Services.AddScoped(sp => sp.GetRequiredService<NpgsqlDataSource>().OpenConnection());

        // Every DbContext uses the shared connection and is also registered as the DbContext
        // base type so HodlerTransactionService can enumerate them via IEnumerable<DbContext>.
        AddSharedDbContext<PortfolioDbContext>(builder);
        AddSharedDbContext<OutboxDbContext>(builder);
        AddSharedDbContext<BitcoinPriceDbContext>(builder);
        AddSharedDbContext<UserDbContext>(builder);

        builder.Services.AddRepositories();

        return builder;
    }

    public static WebApplicationBuilder AddSwagger(this WebApplicationBuilder builder)
    {
        builder.Services
            .AddEndpointsApiExplorer()
            .AddSwaggerGen(options =>
            {
                options.SwaggerDoc(
                    ServiceConstants.ApiVersionShort,
                    new OpenApiInfo
                    {
                        Title = ServiceConstants.Title,
                        Description = null,
                        Version = ServiceConstants.ApiVersion,
                        TermsOfService = null,
                        Contact = null,
                        License = null,
                        Extensions = null
                    });
            });

        return builder;
    }

    private static void AddSharedDbContext<TContext>(WebApplicationBuilder builder)
        where TContext : DbContext
    {
        builder.Services.AddDbContext<TContext>((sp, options) =>
            options.UseNpgsql(
                sp.GetRequiredService<NpgsqlConnection>(),
                ob => ob.MigrationsAssembly(typeof(TContext).Assembly.GetName().Name)));

        // Also register as DbContext base type so HodlerTransactionService receives all
        // contexts via IEnumerable<DbContext> — any future context added here is automatically
        // enlisted in cross-context transactions without touching HodlerTransactionService.
        // Note: direct resolution of DbContext (non-generic) will return the last registered
        // context; always resolve by specific type or IEnumerable<DbContext>.
        builder.Services.AddScoped<DbContext>(sp => sp.GetRequiredService<TContext>());
    }
}