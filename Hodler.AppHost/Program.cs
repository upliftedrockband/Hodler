using Microsoft.Extensions.Configuration;
using Projects;

var builder = DistributedApplication.CreateBuilder(args);

builder.AddDockerComposeEnvironment("compose");

var cache = builder
    .AddRedis("cache")
    .WithContainerName("redis-cache")
    .WithImageTag("7-alpine"); // ARM-compatible tag

const string serviceName = "hodler";
const string apiServiceName = $"{serviceName}-api";
const string dbName = $"{serviceName}-db";

var postgresComponent = builder
    .AddPostgres("postgres", password: builder.AddParameter("postgres-password"))
    // Pin the image before adding the data volume: Aspire derives the mount path from the
    // configured tag (/var/lib/postgresql/data for PostgreSQL 17 and earlier).
    .WithImageTag("15-alpine") // ARM-compatible tag
    .WithDataVolume($"{dbName}-vol")
    .WithPgWeb();

var hodlerDb = postgresComponent
    .AddDatabase(dbName);

// AddProject<T> is obsolete in Aspire 17 in favor of AddDotnetProject, which needs the
// Aspire CLI bundle. Keep the typed overload until the staged SDK migration (see the csproj).
#pragma warning disable CS0618
var apiService = builder
    .AddProject<Hodler_ApiService>(apiServiceName)
    .WithReference(hodlerDb)
    .WithReference(cache)
    .WaitFor(hodlerDb);
#pragma warning restore CS0618

// Run mode only: published Compose artifacts use the combined API image, which already
// embeds the Flutter web build. Locally, Aspire runs the Flutter dev server so the UI
// gets hot reload and shows up next to the API in the dashboard.
// Set Hodler__WebDevServer=false (or Hodler:WebDevServer=false) when Flutter is not installed.
if (
    builder.ExecutionContext.IsRunMode
    && builder.Configuration.GetValue("Hodler:WebDevServer", true)
)
{
    var webRoot = Path.GetFullPath(
        Path.Combine(builder.AppHostDirectory, "..", "Hodler.Mobile")
    );

    var web = builder
        .AddExecutable(
            "web",
            "flutter",
            webRoot,
            "run",
            "-d",
            "web-server",
            "--web-hostname",
            "0.0.0.0"
        )
        .WithHttpEndpoint();

    // Aspire allocates the endpoint port; pass it to the dev server. HODLER_API_URL
    // lets the client bind to the API without the `hodler-embedded` meta tag that the
    // production image injects into index.html.
    web.WithArgs(context =>
    {
        context.Args.Add("--web-port");
        context.Args.Add(web.GetEndpoint("http").Property(EndpointProperty.TargetPort));
        context.Args.Add(
            ReferenceExpression.Create(
                $"--dart-define=HODLER_API_URL={apiService.GetEndpoint("http")}"
            )
        );
    });
}

builder.Build().Run();