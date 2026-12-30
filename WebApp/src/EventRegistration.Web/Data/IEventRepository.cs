using EventRegistration.Web.Models;

namespace EventRegistration.Web.Data;

/// <summary>
/// Reads events through Data API builder. Every event query takes a brand ID,
/// so one brand never shows another's events.
/// </summary>
public interface IEventRepository
{
    Task<Brand?> GetBrandByHostNameAsync(string hostName, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<EventSummary>> GetUpcomingEventsAsync(int brandId, DateOnly asOfDate, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<EventSummary>> GetReservedEventsAsync(int brandId, DateOnly asOfDate, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<EventSummary>> GetPastEventsAsync(int brandId, DateOnly asOfDate, int page, int pageSize, CancellationToken cancellationToken = default);

    /// <summary>A published or cancelled event of this brand, or null.</summary>
    Task<EventDetail?> GetEventBySlugAsync(int brandId, string slug, CancellationToken cancellationToken = default);

    Task<IReadOnlyList<ExternalEvent>> GetExternalEventsAsync(int brandId, DateOnly asOfDate, CancellationToken cancellationToken = default);
}
