using System.Text;
using Hodler.Domain.Token.Models;
using Hodler.Integration.Repositories;
using Hodler.Integration.Repositories.BitcoinPrices.Context;
using Hodler.Integration.Repositories.Outbox.Context;
using Hodler.Integration.Repositories.Portfolios.Context;
using Hodler.Integration.Repositories.Users.Context;
using Hodler.Integration.Repositories.Users.Entities;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using Npgsql;

namespace Hodler.ApiService;

public static class WebApplicationBuilderExtensions
{
    public static WebApplicationBuilder AddAuthentication(
        this WebApplicationBuilder builder
    )
    {
        builder.Services.AddIdentity<User, IdentityRole>(options =>
            {
                options.User.RequireUniqueEmail = true;
                options.Password.RequireDigit = true;
                options.Password.RequireLowercase = true;
                options.Password.RequireUppercase = true;
                options.Password.RequireNonAlphanumeric = true;
                options.Password.RequiredLength = 8;
                options.Password.RequiredUniqueChars = 1;
            })
            .AddEntityFrameworkStores<UserDbContext>()
            .AddDefaultTokenProviders()
            .AddApiEndpoints();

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

                    var domainName = builder.Configuration["DomainName"] ?? "localhost:5469";
                    if (builder.Environment!.IsDevelopment())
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

        builder.Services.AddAuthentication(options =>
            {
                options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
                options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
                options.DefaultScheme = JwtBearerDefaults.AuthenticationScheme;
            })
            .AddJwtBearer(options =>
            {
                var jwtSettings = builder.Configuration.GetSection("JwtSettings").Get<JwtSettings>();

                options.TokenValidationParameters = new TokenValidationParameters
                {
                    ValidateIssuer = true,
                    ValidIssuer = jwtSettings.Issuer,
                    ValidateAudience = true,
                    ValidAudience = jwtSettings.Audience,
                    ValidateIssuerSigningKey = true,
                    IssuerSigningKey = new SymmetricSecurityKey(
                        Encoding.UTF8.GetBytes(jwtSettings.Secret)),
                    ValidateLifetime = true,
                    ClockSkew = TimeSpan.FromMinutes(jwtSettings.ClockSkewMinutes)
                };
                options.Events = new JwtBearerEvents
                {
                    OnMessageReceived = context =>
                    {
                        // Support both Authorization header (mobile) and cookie (web)
                        if (string.IsNullOrEmpty(context.Token))
                        {
                            context.Token = context.Request.Cookies["jwt"];
                        }
                        return Task.CompletedTask;
                    }
                };
            });

        builder.Services.AddAntiforgery(options =>
        {
            // Cookie configuration
            options.Cookie.Name = "XSRF-TOKEN";
            options.Cookie.HttpOnly = false; // Allow JavaScript access
            options.Cookie.SameSite = SameSiteMode.Strict; // CSRF protection
            options.Cookie.SecurePolicy = CookieSecurePolicy.Always; // HTTPS only
            options.Cookie.IsEssential = true; // Required for GDPR compliance

            // Header configuration
            options.HeaderName = "X-XSRF-TOKEN";

            // Additional security
            options.SuppressXFrameOptionsHeader = false; // Keep X-Frame-Options
        });

        builder.Services.Configure<JwtSettings>(builder.Configuration.GetSection("JwtSettings"));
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
                    }
                );


                options.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
                {
                    Description = "JWT Authorization header using the Bearer scheme. Enter 'Bearer' [space] and then your token in the text input below.",
                    Name = "Authorization",
                    In = ParameterLocation.Header,
                    Type = SecuritySchemeType.ApiKey,
                    Scheme = "Bearer"
                });


                options.AddSecurityRequirement(new OpenApiSecurityRequirement()
                {
                    {
                        new OpenApiSecurityScheme
                        {
                            Reference = new OpenApiReference
                            {
                                Type = ReferenceType.SecurityScheme,
                                Id = "Bearer"
                            },
                            Scheme = "oauth2",
                            Name = "Bearer",
                            In = ParameterLocation.Header
                        },
                        new List<string>()
                    }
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