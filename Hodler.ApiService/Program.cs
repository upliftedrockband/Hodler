using Hodler.ApiService;
using Hodler.Application;
using Hodler.Domain;
using Hodler.Domain.Users.Models;
using Hodler.Integration.ExternalApis;
using Hodler.ServiceDefaults;
using Mapster;
using Microsoft.AspNetCore.Identity;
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

// TODO: NEED A RETRY POLICY
// builder.Services.AddHostedService<PriceCatalogBroadcastService>();

// SignalR
builder.Services.AddSignalR();
builder.Services.AddResponseCompression(opts =>
{
    opts.MimeTypes = ResponseCompressionDefaults.MimeTypes.Concat(["application/octet-stream"]);
});

var app = builder.Build();

// Seed default Identity roles
using (var scope = app.Services.CreateScope())
{
    var roleManager = scope.ServiceProvider.GetRequiredService<RoleManager<IdentityRole>>();
    if (!await roleManager.RoleExistsAsync(AuthConfiguration.DefaultRole))
        await roleManager.CreateAsync(new IdentityRole(AuthConfiguration.DefaultRole));
}

// SignalR
app.UseResponseCompression();
// Configure the HTTP request pipeline.
app.UseExceptionHandler();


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

// Serve Flutter web client static files from wwwroot
app.UseStaticFiles();

app.MapDefaultEndpoints();
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers();
// TODO: NEED A RETRY POLICY
// app.MapHub<PriceCatalogHub>("/priceCatalog");

// SPA fallback: serve index.html for non-API routes not matched by static files.
// Unmatched /api/* requests still return 404 instead of the SPA shell.
app.MapFallback(async context =>
{
    if (context.Request.Path.StartsWithSegments("/api"))
    {
        context.Response.StatusCode = StatusCodes.Status404NotFound;
        return;
    }

    var webRootPath = app.Environment.WebRootPath;
    var indexFilePath = string.IsNullOrEmpty(webRootPath)
        ? null
        : Path.Combine(webRootPath, "index.html");

    if (string.IsNullOrEmpty(indexFilePath) || !File.Exists(indexFilePath))
    {
        context.Response.StatusCode = StatusCodes.Status404NotFound;
        context.Response.ContentType = "text/plain";
        await context.Response.WriteAsync("SPA entry point 'index.html' was not found.");
        return;
    }

    context.Response.ContentType = "text/html";
    await context.Response.SendFileAsync(indexFilePath);
});

app.Run();