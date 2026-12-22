using Microsoft.Extensions.Diagnostics.HealthChecks;
using Npgsql;

namespace Hodler.ApiService.Deployment;

/// <summary>
/// Readiness probe: the application is ready only when PostgreSQL can answer a query.
/// The database is the state that must be migrated and reachable before serving traffic.
/// </summary>
internal sealed class DatabaseReadinessHealthCheck(NpgsqlDataSource dataSource) : IHealthCheck
{
    public async Task<HealthCheckResult> CheckHealthAsync(
        HealthCheckContext context,
        CancellationToken cancellationToken = default
    )
    {
        try
        {
            await using var connection = await dataSource.OpenConnectionAsync(cancellationToken);
            await using var command = new NpgsqlCommand("SELECT 1", connection)
            {
                CommandTimeout = 5,
            };
            await command.ExecuteScalarAsync(cancellationToken);

            return HealthCheckResult.Healthy();
        }
        catch (Exception exception) when (!cancellationToken.IsCancellationRequested)
        {
            return HealthCheckResult.Unhealthy("PostgreSQL is not reachable.", exception);
        }
    }
}
