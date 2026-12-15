using System.Net.Http.Headers;
using System.Text.Json;
using Nova.Core.Models;

namespace Nova.Infrastructure.Providers;

/// <summary>
/// Lists the model ids a provider advertises. Ollama answers /api/tags; every
/// cloud preset here speaks the OpenAI wire format and answers /v1/models.
/// </summary>
public static class ModelDiscovery
{
    public static async Task<IReadOnlyList<string>> FetchAsync(
        ProviderRecord provider,
        string? apiKey,
        CancellationToken ct = default)
    {
        var baseUrl = provider.BaseUrl.TrimEnd('/');
        if (string.IsNullOrWhiteSpace(baseUrl))
            throw new InvalidOperationException("This provider has no base URL yet.");

        using var http = new HttpClient { Timeout = TimeSpan.FromSeconds(15) };
        using var response = ProviderKind.IsCloud(provider.ProviderType)
            ? await ListCloudAsync(http, baseUrl, apiKey, ct)
            : await http.GetAsync($"{baseUrl}/api/tags", ct);

        if (!response.IsSuccessStatusCode)
        {
            var detail = (await response.Content.ReadAsStringAsync(ct)).Trim();
            if (detail.Length > 160) detail = detail[..160];
            throw new HttpRequestException(
                $"HTTP {(int)response.StatusCode} from {baseUrl}. {detail}".TrimEnd());
        }

        var body = await response.Content.ReadAsStringAsync(ct);
        return Parse(body);
    }

    /// <summary>Reads both payload shapes: OpenAI's {"data":[{id}]} and Ollama's {"models":[{name}]}.</summary>
    public static IReadOnlyList<string> Parse(string body)
    {
        using var json = JsonDocument.Parse(body);
        var array = json.RootElement.TryGetProperty("data", out var data)
            ? data
            : json.RootElement.TryGetProperty("models", out var models) ? models : default;

        if (array.ValueKind != JsonValueKind.Array) return [];

        // Cloud entries use "id", Ollama entries use "name".
        return array.EnumerateArray()
            .Select(m => m.TryGetProperty("id", out var id) ? id.GetString()
                       : m.TryGetProperty("name", out var name) ? name.GetString()
                       : null)
            .Where(n => !string.IsNullOrWhiteSpace(n))
            .Select(n => n!)
            .Distinct(StringComparer.Ordinal)
            .Order(StringComparer.Ordinal)
            .ToList();
    }

    private static Task<HttpResponseMessage> ListCloudAsync(
        HttpClient http, string baseUrl, string? apiKey, CancellationToken ct)
    {
        var request = new HttpRequestMessage(HttpMethod.Get, $"{baseUrl}/models");
        if (!string.IsNullOrWhiteSpace(apiKey))
            request.Headers.Authorization = new AuthenticationHeaderValue("Bearer", apiKey);

        return http.SendAsync(request, ct);
    }
}
