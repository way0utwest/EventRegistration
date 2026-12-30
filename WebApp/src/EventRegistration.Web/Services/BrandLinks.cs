namespace EventRegistration.Web.Services;

/// <summary>Turns links to a brand's own site into relative links, so they work on any host the app runs on.</summary>
public static class BrandLinks
{
    /// <summary>
    /// Returns the path, query and fragment when <paramref name="url"/> points at the brand's host
    /// (with or without www.); otherwise returns <paramref name="url"/> unchanged.
    /// </summary>
    public static string? Relative(string? url, string brandHostName)
    {
        if (string.IsNullOrWhiteSpace(url)
            || !Uri.TryCreate(url.Trim(), UriKind.Absolute, out var uri)
            || uri.Scheme is not ("http" or "https"))
        {
            return url;
        }

        var host = uri.Host.StartsWith("www.", StringComparison.OrdinalIgnoreCase) ? uri.Host[4..] : uri.Host;
        var brandHost = brandHostName.StartsWith("www.", StringComparison.OrdinalIgnoreCase) ? brandHostName[4..] : brandHostName;

        return string.Equals(host, brandHost, StringComparison.OrdinalIgnoreCase)
            ? uri.PathAndQuery + uri.Fragment
            : url;
    }
}
