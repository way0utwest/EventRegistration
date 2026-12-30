using EventRegistration.Web.Data;
using EventRegistration.Web.Models;
using Microsoft.Extensions.Caching.Memory;
using Microsoft.Extensions.Options;

namespace EventRegistration.Web.Services;

/// <summary>The request's host name picks the brand. Unknown host names get no brand.</summary>
public sealed class BrandResolver(IEventRepository repository, IMemoryCache cache, IOptions<BrandOptions> options)
{
    private static readonly TimeSpan CacheFor = TimeSpan.FromMinutes(5);

    public async Task<Brand?> ResolveAsync(string requestHost, CancellationToken cancellationToken = default)
    {
        var hostName = BrandHostName(requestHost, options.Value.DefaultHostName);
        if (hostName is null)
        {
            return null;
        }

        return await cache.GetOrCreateAsync($"brand:{hostName}", async entry =>
        {
            entry.AbsoluteExpirationRelativeToNow = CacheFor;
            return await repository.GetBrandByHostNameAsync(hostName, cancellationToken);
        });
    }

    /// <summary>
    /// Turns a request host into the host name stored in Brands: lower case, no port, no leading www.
    /// Local addresses use the configured default brand, or none.
    /// A name under .localhost, such as dayofdata.org.localhost, stands for the brand host in front of it,
    /// so each brand can be opened locally. Browsers send every *.localhost name to this machine.
    /// </summary>
    internal static string? BrandHostName(string requestHost, string? defaultHostName)
    {
        var host = requestHost.Trim().ToLowerInvariant();
        if (host.StartsWith("www.", StringComparison.Ordinal))
        {
            host = host[4..];
        }

        const string LocalSuffix = ".localhost";
        if (host.EndsWith(LocalSuffix, StringComparison.Ordinal) && host.Length > LocalSuffix.Length)
        {
            host = host[..^LocalSuffix.Length];
            if (host.StartsWith("www.", StringComparison.Ordinal))
            {
                host = host[4..];
            }
        }

        if (host is "localhost" or "127.0.0.1" or "[::1]" or "::1" or "host.docker.internal")
        {
            return string.IsNullOrWhiteSpace(defaultHostName) ? null : defaultHostName.Trim().ToLowerInvariant();
        }

        return host.Length == 0 ? null : host;
    }
}

/// <summary>Finds the brand for every request and stores it in HttpContext.Items.</summary>
public sealed class BrandMiddleware(RequestDelegate next)
{
    private const string ItemKey = "Brand";

    public async Task InvokeAsync(HttpContext context, BrandResolver resolver)
    {
        if (context.Request.Path.StartsWithSegments("/health") || context.Request.Path.StartsWithSegments("/css")
            || context.Request.Path.StartsWithSegments("/Error"))
        {
            await next(context);
            return;
        }

        var brand = await resolver.ResolveAsync(context.Request.Host.Host, context.RequestAborted);
        if (brand is null)
        {
            context.Response.StatusCode = StatusCodes.Status404NotFound;
            return;
        }

        context.Items[ItemKey] = brand;
        await next(context);
    }

    public static Brand GetBrand(HttpContext context) =>
        context.Items[ItemKey] as Brand
        ?? throw new InvalidOperationException("No brand for this request. Is BrandMiddleware registered?");
}
