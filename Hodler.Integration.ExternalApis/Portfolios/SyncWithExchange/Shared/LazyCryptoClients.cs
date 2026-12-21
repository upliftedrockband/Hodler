using System.Runtime.CompilerServices;
using CryptoClients.Net.Interfaces;
using Kraken.Net.Interfaces.Clients;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace Hodler.Integration.ExternalApis.Portfolios.SyncWithExchange.Shared;

/// <summary>
/// Builds the CryptoClients.Net exchange clients on the first exchange sync instead of at startup.
/// </summary>
/// <remarks>
/// <c>AddCryptoClients()</c> references a client for every supported exchange, so calling it while
/// the host starts loads ~20 exchange assemblies (about 50 MB on disk, most of it mapped into the
/// process) even on instances that never connect an exchange. The registrations live in a private
/// container built on demand; the method that touches them is never inlined, so the assemblies stay
/// unloaded until a user actually syncs an exchange.
/// </remarks>
internal sealed class LazyCryptoClients(ILoggerFactory loggerFactory) : IDisposable
{
    private readonly object _gate = new();
    private ServiceProvider? _provider;

    public IExchangeRestClient RestClient => Provider.GetRequiredService<IExchangeRestClient>();

    /// <summary>The Kraken client used by the dedicated Kraken ledger import.</summary>
    public IKrakenRestClient Kraken => Provider.GetRequiredService<IKrakenRestClient>();

    internal bool IsBuilt => _provider is not null;

    private ServiceProvider Provider
    {
        get
        {
            if (_provider is not null)
                return _provider;

            lock (_gate)
                return _provider ??= Build(loggerFactory);
        }
    }

    [MethodImpl(MethodImplOptions.NoInlining)]
    private static ServiceProvider Build(ILoggerFactory loggerFactory)
    {
        var services = new ServiceCollection();
        services.AddSingleton(loggerFactory);
        services.AddSingleton(typeof(ILogger<>), typeof(Logger<>));
        services.AddCryptoClients();
        return services.BuildServiceProvider();
    }

    public void Dispose() => _provider?.Dispose();
}
