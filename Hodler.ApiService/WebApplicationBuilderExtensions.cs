using Hodler.Integration.Repositories;
using Hodler.Integration.Repositories.BitcoinPrices.Context;
using Hodler.Integration.Repositories.Portfolios.Context;
using Hodler.Integration.Repositories.Users.Context;
using Hodler.Integration.Repositories.Users.Entities;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.OpenApi.Models;

namespace Hodler.ApiService;

public static class WebApplicationBuilderExtensions
{
    public static WebApplicationBuilder AddAuthentication(
        this WebApplicationBuilder builder,
        IConfiguration configuration
    )
    {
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
                    options.Cookie.SecurePolicy = CookieSecurePolicy.SameAsRequest;
                    options.ExpireTimeSpan = TimeSpan.FromMinutes(60);
                    options.SlidingExpiration = true;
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
                        .AllowCredentials(); // Allow credentials (cookies)

                    var env = builder.Services
                        .BuildServiceProvider()
                        .GetService<IWebHostEnvironment>();

                    Console.WriteLine(env.EnvironmentName);

                    // For development only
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
        builder.AddNpgsqlDbContext<PortfolioDbContext>(ServiceConstants.DatabaseName, null, ConfigureDbContextOptions);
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