using System.Globalization;
using EventRegistration.Web.Models;

namespace EventRegistration.Web.Data;

public sealed class EventRepository(DataApiClient api) : IEventRepository
{
    // REST paths from DataApi/dab-config.json.
    internal const string BrandByHostPath = "brand-by-host";
    internal const string UpcomingEventsPath = "upcoming-events";
    internal const string ReservedEventsPath = "reserved-events";
    internal const string PastEventsPath = "past-events";
    internal const string ExternalEventsPath = "external-events";
    internal const string EventBySlugPath = "event-by-slug";

    public async Task<Brand?> GetBrandByHostNameAsync(string hostName, CancellationToken cancellationToken = default)
    {
        var rows = await api.ExecuteAsync<Brand>(BrandByHostPath, [new("HostName", hostName)], cancellationToken);
        return rows.Count > 0 ? rows[0] : null;
    }

    public Task<IReadOnlyList<EventSummary>> GetUpcomingEventsAsync(int brandId, DateOnly asOfDate, CancellationToken cancellationToken = default) =>
        api.ExecuteAsync<EventSummary>(UpcomingEventsPath, BrandAndDate(brandId, asOfDate), cancellationToken);

    public Task<IReadOnlyList<EventSummary>> GetReservedEventsAsync(int brandId, DateOnly asOfDate, CancellationToken cancellationToken = default) =>
        api.ExecuteAsync<EventSummary>(ReservedEventsPath, BrandAndDate(brandId, asOfDate), cancellationToken);

    public Task<IReadOnlyList<EventSummary>> GetPastEventsAsync(int brandId, DateOnly asOfDate, int page, int pageSize, CancellationToken cancellationToken = default) =>
        api.ExecuteAsync<EventSummary>(
            PastEventsPath,
            [
                .. BrandAndDate(brandId, asOfDate),
                new("Page", page.ToString(CultureInfo.InvariantCulture)),
                new("PageSize", pageSize.ToString(CultureInfo.InvariantCulture)),
            ],
            cancellationToken);

    public async Task<EventDetail?> GetEventBySlugAsync(int brandId, string slug, CancellationToken cancellationToken = default)
    {
        var rows = await api.ExecuteAsync<EventDetailRow>(
            EventBySlugPath,
            [new("BrandID", brandId.ToString(CultureInfo.InvariantCulture)), new("Slug", slug)],
            cancellationToken);
        return rows.Count > 0 ? EventDetail.Parse(rows[0]) : null;
    }

    public Task<IReadOnlyList<ExternalEvent>> GetExternalEventsAsync(int brandId, DateOnly asOfDate, CancellationToken cancellationToken = default) =>
        api.ExecuteAsync<ExternalEvent>(ExternalEventsPath, BrandAndDate(brandId, asOfDate), cancellationToken);

    private static KeyValuePair<string, string>[] BrandAndDate(int brandId, DateOnly asOfDate) =>
    [
        new("BrandID", brandId.ToString(CultureInfo.InvariantCulture)),
        new("AsOfDate", asOfDate.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture)),
    ];
}
