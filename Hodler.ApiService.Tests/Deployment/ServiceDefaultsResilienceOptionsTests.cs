using Hodler.ServiceDefaults;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;

namespace Hodler.ApiService.Tests.Deployment;

public class ServiceDefaultsResilienceOptionsTests
{
    [Fact]
    public async Task ServiceDefaults_ResilienceOptionsPassStartupValidation()
    {
        // Startup validation caught a circuit-breaker sampling window conflict only when the
        // real host started; building and starting the defaults here keeps that regression
        // inside the regular test run instead of a production crash loop.
        var builder = Host.CreateApplicationBuilder();
        builder.AddServiceDefaults();
        using var host = builder.Build();

        // Building the default client pipeline forces the resilience options to validate.
        host.Services.GetRequiredService<IHttpClientFactory>().CreateClient("resilience-test");

        await host.StartAsync();
        await host.StopAsync();
    }
}
