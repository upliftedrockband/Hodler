using System.Runtime.CompilerServices;
using Hodler.ApiService.Mappings.Portfolios;
using Mapster;

namespace Hodler.ApiService.Tests;

/// <summary>
/// Some mappings call <c>Adapt&lt;T&gt;()</c> inside their expressions (e.g.
/// <see cref="PortfolioSummaryMapping"/>), so those nested maps resolve against
/// <see cref="TypeAdapterConfig.GlobalSettings"/> instead of the config passed to the outer
/// adapt call. The API scans every layer's assembly during startup; doing the same once here,
/// before any test runs, keeps the tests independent of each other's execution order.
/// </summary>
internal static class MapsterTestSetup
{
    [ModuleInitializer]
    internal static void Initialize() =>
        TypeAdapterConfig.GlobalSettings.Scan(
            typeof(PortfolioSummaryMapping).Assembly,
            typeof(Hodler.Application.ServiceCollectionExtensions).Assembly,
            typeof(Hodler.Integration.ExternalApis.ServiceCollectionExtensions).Assembly,
            typeof(Hodler.Integration.Repositories.ServiceCollectionExtensions).Assembly
        );
}
