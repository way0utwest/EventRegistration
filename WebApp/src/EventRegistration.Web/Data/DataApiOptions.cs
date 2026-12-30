namespace EventRegistration.Web.Data;

public sealed class DataApiOptions
{
    public const string SectionName = "DataApi";

    /// <summary>DAB's REST root, ending in a slash, such as http://dab:5000/api/.</summary>
    public string BaseUrl { get; set; } = "http://localhost:5000/api/";

    /// <summary>DAB's health endpoint, which sits at the root of the server, not under /api.</summary>
    public Uri HealthUrl => new(new Uri(BaseUrl), "/health");
}
