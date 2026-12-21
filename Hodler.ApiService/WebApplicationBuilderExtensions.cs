using System.IdentityModel.Tokens.Jwt;
using System.Runtime.CompilerServices;
using System.Security.Claims;
using System.Text;
using Hodler.ApiService.Deployment;
using Hodler.ApiService.Filters;
using Hodler.ApiService.Users.Services;
using Hodler.Application.Auth;
using Hodler.Application.Users.Services;
using Hodler.Domain.Users.Models;
using Hodler.Domain.Users.Ports;
using Hodler.Integration.Repositories;
using Hodler.Integration.Repositories.BitcoinPrices.Context;
using Hodler.Integration.Repositories.Outbox.Context;
using Hodler.Integration.Repositories.Portfolios.Context;
using Hodler.Integration.Repositories.Users.Context;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.OpenApi.Models;
using Npgsql;
using Entities = Hodler.Integration.Repositories.Users.Entities;

namespace Hodler.ApiService;

public static class WebApplicationBuilderExtensions
{
    public static WebApplicationBuilder AddAuthentication(
        this WebApplicationBuilder builder
    )
    {
        var jwtSettings = builder.Configuration.GetSection("Jwt").Get<JwtSettings>()
                          ?? throw new InvalidOperationException("JWT settings ('Jwt' section) are missing from configuration.");

        if (string.IsNullOrWhiteSpace(jwtSettings.SecretKey))
        {
            // A key derived from the database connection is recoverable from the
            // connection string (and from the defaults in this repository), so it is
            // only acceptable while developing. Every real deployment must provide a
            // secret of its own; fail closed instead of silently using derived material.
            if (!builder.Environment.IsDevelopment())
                throw new InvalidOperationException(
                    "JWT secret key is missing. Set JWT_SECRET_KEY (Jwt__SecretKey) to a random value of at least 32 characters before starting outside Development.");

            // Only derive when no secret is configured anywhere. Deriving over an
            // explicit appsettings/environment value silently replaced the key and
            // made exchange credentials unreadable when the database password changed.
            var derivedSecret = DeploymentEnvironment.DeriveJwtSecret(
                builder.Configuration.GetConnectionString(ServiceConstants.DatabaseName));

            if (!string.IsNullOrWhiteSpace(derivedSecret))
            {
                jwtSettings.SecretKey = derivedSecret;
                builder.Configuration["Jwt:SecretKey"] = derivedSecret;
                Console.Error.WriteLine(
                    "JWT_SECRET_KEY is not set; deriving a development-only JWT signing key and the exchange-credential key "
                    + "from the database connection. Set JWT_SECRET_KEY or API_KEY_ENCRYPTION_KEY outside Development."
                );
            }
        }

        if (string.IsNullOrWhiteSpace(jwtSettings.SecretKey))
            throw new InvalidOperationException(
                "JWT secret key is missing. Set the 'Jwt__SecretKey' environment variable with a secret that is at least 32 characters long.");

        var secretKeyBytes = Encoding.UTF8.GetBytes(jwtSettings.SecretKey);
        if (secretKeyBytes.Length < 32)
            throw new InvalidOperationException(
                "JWT secret key is too short. The secret must be at least 32 bytes long for HMAC-SHA256 signing.");

        builder.Services.Configure<JwtSettings>(builder.Configuration.GetSection("Jwt"));
        builder.Services.Configure<TwoFactorSettings>(
            builder.Configuration.GetSection("TwoFactor")
        );
        builder.Services.Configure<LoginAttemptSettings>(
            builder.Configuration.GetSection("LoginAttempts")
        );
        // A typo in Registration:Mode must stop startup rather than silently leave
        // sign-up open on an instance that was meant to be closed.
        builder.Services
            .AddOptions<RegistrationSettings>()
            .BindConfiguration(RegistrationSettings.SectionName)
            .Validate(
                settings => Enum.IsDefined(settings.Mode),
                "Registration:Mode must be Open, FirstUserOnly or Closed.")
            .ValidateOnStart();
        builder.Services.AddSingleton<IJwtTokenService, JwtService>();
        builder.Services.AddScoped<ITwoFactorChallengeStore, RedisTwoFactorChallengeStore>();
        builder.Services.AddScoped<ILoginAttemptLimiter, RedisLoginAttemptLimiter>();

        var key = new SymmetricSecurityKey(secretKeyBytes);

        builder.Services
            .AddAuthentication(options =>
            {
                options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
                options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
            })
            .AddJwtBearer(options =>
            {
                options.MapInboundClaims = false;

                options.TokenValidationParameters = new TokenValidationParameters
                {
                    ValidateIssuer = true,
                    ValidIssuer = jwtSettings.Issuer,
                    ValidateAudience = true,
                    ValidAudience = jwtSettings.Audience,
                    ValidateIssuerSigningKey = true,
                    IssuerSigningKey = key,
                    ValidateLifetime = true,
                    ClockSkew = TimeSpan.Zero,
                    NameClaimType = JwtRegisteredClaimNames.Sub,
                    RoleClaimType = ClaimTypes.Role
                };

                options.Events = new JwtBearerEvents
                {
                    // Browsers cannot attach an Authorization header to a WebSocket
                    // handshake, so the SignalR client sends the token as access_token
                    // in the query string. Only honour it for the hub endpoints; the
                    // REST surface keeps using the header exclusively.
                    OnMessageReceived = context =>
                    {
                        var accessToken = context.Request.Query["access_token"];

                        if (!string.IsNullOrEmpty(accessToken)
                            && context.HttpContext.Request.Path.StartsWithSegments("/hub"))
                        {
                            context.Token = accessToken;
                        }

                        return Task.CompletedTask;
                    },
                    OnAuthenticationFailed = context =>
                    {
                        var logger = context.HttpContext.RequestServices
                            .GetRequiredService<ILoggerFactory>()
                            .CreateLogger("JwtBearerEvents");

                        logger.LogWarning(context.Exception,
                            message: "JWT authentication failed for request {Path}",
                            context.HttpContext.Request.Path);

                        return Task.CompletedTask;
                    },
                    OnChallenge = context =>
                    {
                        context.HandleResponse();
                        context.Response.StatusCode = StatusCodes.Status401Unauthorized;

                        if (!string.IsNullOrEmpty(context.Error) || !string.IsNullOrEmpty(context.ErrorDescription))
                        {
                            var logger = context.HttpContext.RequestServices
                                .GetRequiredService<ILoggerFactory>()
                                .CreateLogger("JwtBearerEvents");

                            logger.LogWarning(
                                message: "JWT challenge: Error={Error}, Description={Description}",
                                context.Error, context.ErrorDescription);
                        }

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
            var allowedOrigins = builder.Configuration
                .GetSection("Cors:AllowedOrigins")
                .Get<string[]>() ?? [];

            options.AddPolicy(
                ServiceConstants.CorsPolicy,
                policy =>
                {
                    policy.AllowAnyMethod().AllowAnyHeader();

                    if (allowedOrigins.Length > 0)
                    {
                        // An explicit allowlist is the supported production setup:
                        // the SPA is normally served from the API origin, so only
                        // extra origins (a separate web client, a preview URL) need
                        // to be named here.
                        policy.WithOrigins(allowedOrigins);
                    }
                    else if (builder.Environment.IsDevelopment())
                    {
                        // The Aspire Flutter dev server runs on another port, so
                        // development keeps the previous permissive behaviour.
                        policy.AllowAnyOrigin();
                    }
                    else
                    {
                        // No cross-origin client is configured; same-origin requests
                        // work without CORS headers. This is intentionally closed.
                        policy.WithOrigins([]);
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
            .AddRoles<IdentityRole>()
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

        // Exchange API credentials are encrypted at rest with AES-256-GCM. Every
        // candidate secret is tried when decrypting, so credentials written under a
        // previous secret keep working; only the first one encrypts. A dedicated key
        // is always preferred as the primary: signing tokens and protecting stored
        // exchange keys should not depend on the same root secret, even though HKDF
        // separation keeps the derived bytes different.
        var jwtSecret = builder.Configuration["Jwt:SecretKey"];
        var dedicatedSecret = builder.Configuration["ApiKeyEncryption:Key"];
        var derivedSecret = DeploymentEnvironment.DeriveJwtSecret(
            builder.Configuration.GetConnectionString(ServiceConstants.DatabaseName));

        var apiKeyEncryptionSecrets = new List<string?>();

        if (!string.IsNullOrWhiteSpace(dedicatedSecret))
        {
            apiKeyEncryptionSecrets.Add(dedicatedSecret);
            apiKeyEncryptionSecrets.Add(jwtSecret);
        }
        else
        {
            apiKeyEncryptionSecrets.Add(jwtSecret);

            if (!builder.Environment.IsDevelopment())
                Console.Error.WriteLine(
                    "API_KEY_ENCRYPTION_KEY is not set; exchange credentials are encrypted with the JWT secret. "
                    + "Set a dedicated API_KEY_ENCRYPTION_KEY so compromising token signing does not also expose stored exchange keys."
                );
        }

        apiKeyEncryptionSecrets.Add(derivedSecret);

        builder.Services.AddSingleton<IApiKeyEncryptionService>(
            new ApiKeyEncryptionService(
                apiKeyEncryptionSecrets
                    .Where(secret => !string.IsNullOrWhiteSpace(secret))
                    .Select(secret => secret!)));

        builder.Services.AddRepositories();

        return builder;
    }

    /// <summary>
    /// Redis when a cache connection is configured, otherwise the process-local cache.
    /// </summary>
    /// <remarks>
    /// Without a cache connection (single-container hosts such as PikaPods, small home servers)
    /// <see cref="Microsoft.Extensions.Caching.Distributed.IDistributedCache"/> is
    /// <c>MemoryDistributedCache</c>, which stores entries in an in-process
    /// <see cref="Microsoft.Extensions.Caching.Memory.MemoryCache"/>: cached external API responses,
    /// login-attempt counters and 2FA challenges then live in this one process. That is correct for
    /// a single instance and lost on restart. The Redis registration lives in its own method so the
    /// Redis client assemblies are never loaded when Redis is not used.
    /// </remarks>
    public static WebApplicationBuilder AddHodlerCache(this WebApplicationBuilder builder)
    {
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
            AddRedisCache(builder);
        }

        return builder;
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    private static void AddRedisCache(WebApplicationBuilder builder) =>
        builder.AddRedisDistributedCache(ServiceConstants.RedisCache);

    /// <summary>Swagger UI and document; only called when Swagger is enabled.</summary>
    [MethodImpl(MethodImplOptions.NoInlining)]
    public static WebApplication UseSwaggerEndpoints(this WebApplication app)
    {
        app.UseSwagger();
        app.UseSwaggerUI(c =>
        {
            c.SwaggerEndpoint(
                "/swagger/v1/swagger.json",
                ServiceConstants.SwaggerDocumentName
            );
        });

        return app;
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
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
                        []
                    }
                });

                options.OperationFilter<FileUploadOperationFilter>();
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