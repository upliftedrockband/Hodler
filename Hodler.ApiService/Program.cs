using Hodler.ApiService;
using Hodler.ApiService.Hubs;
using Hodler.Application;
using Hodler.Domain;
using Hodler.Integration.ExternalApis;
using Hodler.ServiceDefaults;
using Mapster;
using Microsoft.AspNetCore.ResponseCompression;

var builder = WebApplication.CreateBuilder(args);

// Add service defaults & Aspire components.
builder.AddServiceDefaults();
TypeAdapterConfig.GlobalSettings.Scan(typeof(Program).Assembly);

// todo extend webappbuilder instead
// Hodler Service Layers.
builder.Services
    .AddDomain()
    .AddApplication()
    .AddExternalApis();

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
builder.Services.AddHostedService<RealTimePortfolioTrackingService>();

var app = builder.Build();

// SignalR
app.UseResponseCompression();
// Configure the HTTP request pipeline.
app.UseExceptionHandler();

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

    // Auto-authorize: intercept auth responses and apply the Bearer token automatically
    c.UseResponseInterceptor("""
                                 (response) => {
                                     if (response.ok && response.obj && response.obj.accessToken) {
                                         const token = response.obj.accessToken;
                                         window.ui.preauthorizeApiKey('Bearer', token);
                                     }
                                     return response;
                                 }
                             """);
});

app.UseCors(ServiceConstants.CorsPolicyAllowAll);


app.MapDefaultEndpoints();
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();
app.MapHub<TrackPortfolioSummaryHub>("/hub/trackPortfolioSummary");

// SPA fallback: serve index.html for non-API routes not matched by static files.
app.MapFallbackToFile("index.html");

app.Run();