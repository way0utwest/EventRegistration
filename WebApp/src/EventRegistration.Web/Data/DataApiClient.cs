using System.Net;
using System.Text.Json;

namespace EventRegistration.Web.Data;

/// <summary>
/// Calls Data API builder's REST endpoints. Each endpoint runs one web stored procedure
/// and returns its first result set as {"value": [...]}.
/// </summary>
public sealed class DataApiClient(HttpClient http)
{
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    public async Task<IReadOnlyList<T>> ExecuteAsync<T>(
        string entityPath,
        IEnumerable<KeyValuePair<string, string>> parameters,
        CancellationToken cancellationToken = default)
    {
        var query = string.Join("&", parameters.Select(p =>
            $"{Uri.EscapeDataString(p.Key)}={Uri.EscapeDataString(p.Value)}"));
        var requestUri = query.Length == 0 ? entityPath : $"{entityPath}?{query}";

        using var response = await http.GetAsync(requestUri, cancellationToken);
        if (response.StatusCode == HttpStatusCode.NotFound)
        {
            throw new DataApiException($"Data API builder has no endpoint '{entityPath}'.");
        }

        response.EnsureSuccessStatusCode();

        var body = await response.Content.ReadFromJsonAsync<DataApiResponse<T>>(Json, cancellationToken);
        return body?.Value ?? [];
    }

    private sealed record DataApiResponse<T>(List<T>? Value);
}

public sealed class DataApiException(string message) : Exception(message);
