using EventRegistration.Web.Data;
using Microsoft.Extensions.Diagnostics.HealthChecks;
using Microsoft.Extensions.Options;

namespace EventRegistration.Web.Services;

/// <summary>Healthy when DAB answers its health endpoint, which also checks its database connection.</summary>
public sealed class DataApiHealthCheck(IHttpClientFactory httpClientFactory, IOptions<DataApiOptions> options) : IHealthCheck
{
    public async Task<HealthCheckResult> CheckHealthAsync(HealthCheckContext context, CancellationToken cancellationToken = default)
    {
        try
        {
            var client = httpClientFactory.CreateClient(nameof(DataApiHealthCheck));
            using var response = await client.GetAsync(options.Value.HealthUrl, cancellationToken);
            return response.IsSuccessStatusCode
                ? HealthCheckResult.Healthy("Data API builder and its database are reachable.")
                : HealthCheckResult.Unhealthy($"Data API builder returned {(int)response.StatusCode}.");
        }
        catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException)
        {
            return HealthCheckResult.Unhealthy("Data API builder is unreachable.", ex);
        }
    }
}
