namespace EventRegistration.Web.Services;

/// <summary>Checks addresses from the database before they become links or frames.</summary>
public static class SafeUrl
{
    /// <summary>True for an absolute http or https address.</summary>
    public static bool IsWeb(string? url) =>
        !string.IsNullOrWhiteSpace(url)
        && Uri.TryCreate(url.Trim(), UriKind.Absolute, out var uri)
        && uri.Scheme is "http" or "https";

    /// <summary>The address if it is http or https, otherwise null, so a javascript: link is never rendered.</summary>
    public static string? Web(string? url) => IsWeb(url) ? url!.Trim() : null;

    /// <summary>The address if it is a Zeffy embed form (https://www.zeffy.com/embed/...), otherwise null.</summary>
    public static string? ZeffyEmbed(string? url) =>
        IsWeb(url)
        && Uri.TryCreate(url!.Trim(), UriKind.Absolute, out var uri)
        && uri.Scheme == "https"
        && string.Equals(uri.Host, "www.zeffy.com", StringComparison.OrdinalIgnoreCase)
        && uri.AbsolutePath.StartsWith("/embed/", StringComparison.OrdinalIgnoreCase)
            ? uri.AbsoluteUri
            : null;

    /// <summary>The address if it is a Google Maps embed, otherwise null.</summary>
    public static string? MapEmbed(string? url) =>
        IsWeb(url)
        && Uri.TryCreate(url!.Trim(), UriKind.Absolute, out var uri)
        && uri.Scheme == "https"
        && string.Equals(uri.Host, "www.google.com", StringComparison.OrdinalIgnoreCase)
        && uri.AbsolutePath.StartsWith("/maps/embed", StringComparison.OrdinalIgnoreCase)
            ? uri.AbsoluteUri
            : null;

    /// <summary>A link to an X profile, or null if the handle has characters X does not allow.</summary>
    public static string? XProfile(string? handle)
    {
        var h = handle?.Trim().TrimStart('@');
        return !string.IsNullOrEmpty(h) && h.Length <= 15 && h.All(c => char.IsAsciiLetterOrDigit(c) || c == '_')
            ? $"https://x.com/{h}"
            : null;
    }
}
