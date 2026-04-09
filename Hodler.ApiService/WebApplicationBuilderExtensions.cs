using Hodler.ApiService.Auth;
using Hodler.Application.Users.Services;
using Hodler.Domain.Users.Models;
using Hodler.Integration.Repositories;
using Hodler.Integration.Repositories.BitcoinPrices.Context;
using Hodler.Integration.Repositories.Outbox.Context;
using Hodler.Integration.Repositories.Portfolios.Context;
using Hodler.Integration.Repositories.Users.Context;
using Entities = Hodler.Integration.Repositories.Users.Entities;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using Npgsql;
using System.Text;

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

        var jwtSettings = builder.Configuration.GetSection("Jwt").Get<JwtSettings>()
            ?? throw new InvalidOperationException("JWT settings ('Jwt' section) are missing from configuration.");

        builder.Services.Configure<JwtSettings>(builder.Configuration.GetSection("Jwt"));
        builder.Services.AddSingleton<IJwtTokenService, JwtService>();

        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(jwtSettings.SecretKey));

        builder.Services
            .AddAuthentication(options =>
            {
                options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
                options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
            })
            .AddJwtBearer(options =>
            {
                options.TokenValidationParameters = new TokenValidationParameters
                {
                    ValidateIssuer = true,
                    ValidIssuer = jwtSettings.Issuer,
                    ValidateAudience = true,
                    ValidAudience = jwtSettings.Audience,
                    ValidateIssuerSigningKey = true,
                    IssuerSigningKey = key,
                    ValidateLifetime = true,
                    ClockSkew = TimeSpan.Zero
                };

                options.Events = new JwtBearerEvents
                {
                    OnMessageReceived = context =>
                    {
                        // Authorization header takes precedence (mobile clients)
                        if (!string.IsNullOrEmpty(context.Request.Headers.Authorization.ToString()))
                            return Task.CompletedTask;

                        // Fall back to jwt cookie (web clients)
                        if (context.Request.Cookies.TryGetValue(ServiceConstants.AccessTokenCookie, out var cookieToken))
                            context.Token = cookieToken;

                        return Task.CompletedTask;
                    },
                    OnChallenge = context =>
                    {
                        context.HandleResponse();
                        context.Response.StatusCode = StatusCodes.Status401Unauthorized;
                        return Task.CompletedTask;
                    },
                    OnForbidden = context =>
                    {
                        context.Response.StatusCode = StatusCodes.Status403Forbidden;
                        return Task.CompletedTask;
                    }
                };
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

                    var domainName = builder.Configuration["DomainName"] ?? "localhost:5469";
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
            .AddIdentityCore<Entities.User>(options =>
            {
                options.Password.RequireDigit = AuthConfiguration.PasswordRequireDigit;
                options.Password.RequireLowercase = AuthConfiguration.PasswordRequireLowercase;
                options.Password.RequiredLength = AuthConfiguration.PasswordMinLength;
                options.Password.RequireNonAlphanumeric = AuthConfiguration.PasswordRequireNonAlphanumeric;
                options.Password.RequireUppercase = AuthConfiguration.PasswordRequireUppercase;
            })
            .AddEntityFrameworkStores<UserDbContext>()
            .AddDefaultTokenProviders();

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

                options.AddSecurityDefinition("Bearer", new OpenApiSecurityScheme
                {
                    Description = "JWT Authorization header using the Bearer scheme. Example: \"Authorization: Bearer {token}\"",
                    Name = "Authorization",
                    In = ParameterLocation.Header,
                    Type = SecuritySchemeType.Http,
                    Scheme = "bearer",
                    BearerFormat = "JWT"
                });

                options.AddSecurityRequirement(new OpenApiSecurityRequirement
                {
                    {
                        new OpenApiSecurityScheme
                        {
                            Reference = new OpenApiReference
                            {
                                Type = ReferenceType.SecurityScheme,
                                Id = "Bearer"
                            }
                        },
                        Array.Empty<string>()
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