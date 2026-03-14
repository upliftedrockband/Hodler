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
        this WebApplicationBuilder builder,
        IConfiguration configuration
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

                    if (env!.IsDevelopment())
                    {
                        policy.SetIsOriginAllowed(origin =>
                            origin.StartsWith("http://localhost:")
                            || origin.StartsWith("https://localhost:")
                            || origin.StartsWith("http://127.0.0.1:")
                            || origin.StartsWith("https://127.0.0.1:")
                            || origin.StartsWith("http://10.0.2.2:"));
                    }
                    else
                    {
                        // Production configuration
                        policy.WithOrigins("cloudhodlerinstance");
                    }
                });
        });

        builder.Services.AddDbContext<UserDbContext>(options =>
        {
            var connectionString = configuration.GetConnectionString(ServiceConstants.DatabaseName);

            options.UseNpgsql(connectionString);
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
        var connectionString = builder.Configuration.GetConnectionString(ServiceConstants.DatabaseName)
            ?? throw new InvalidOperationException(
                $"Connection string '{ServiceConstants.DatabaseName}' not found.");

        // One shared scoped NpgsqlConnection per request scope — Portfolio and Outbox DbContexts use this
        // connection so they can be atomically enlisted in the same database transaction.
        builder.Services.AddScoped(_ => new NpgsqlConnection(connectionString));

        // PortfolioDbContext uses the shared connection (participates in aggregate transactions)
        builder.Services.AddDbContext<PortfolioDbContext>((sp, options) =>
            options.UseNpgsql(
                sp.GetRequiredService<NpgsqlConnection>(),
                ob => ob.MigrationsAssembly(typeof(PortfolioDbContext).Assembly.GetName().Name)));

        // OutboxDbContext uses the same shared connection (atomic with Portfolio writes)
        builder.Services.AddDbContext<OutboxDbContext>((sp, options) =>
            options.UseNpgsql(
                sp.GetRequiredService<NpgsqlConnection>(),
                ob => ob.MigrationsAssembly(typeof(OutboxDbContext).Assembly.GetName().Name)));

        // BitcoinPriceDbContext has no aggregate-transaction requirements — keep Aspire registration
        builder.AddNpgsqlDbContext<BitcoinPriceDbContext>(ServiceConstants.DatabaseName, null, ConfigureDbContextOptions);

        builder.Services.AddRepositories();

        return builder;

        void ConfigureDbContextOptions(DbContextOptionsBuilder optionsBuilder) =>
            optionsBuilder
                .UseNpgsql(ob => ob.MigrationsAssembly(typeof(BitcoinPriceDbContext).Assembly.GetName().Name));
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
}