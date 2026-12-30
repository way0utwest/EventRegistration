namespace EventRegistration.Web.Models;

/// <summary>
/// One row from web.GetUpcomingEvents, web.GetReservedEvents or web.GetPastEvents.
/// Dates are local to the event's own time zone. TotalEvents is set by GetPastEvents only.
/// </summary>
public sealed record EventSummary(
    int ID,
    int EventNumber,
    string Slug,
    string Title,
    DateTime StartDate,
    DateTime EndDate,
    string TimeZoneId,
    bool IsVirtual,
    string? City,
    string? Region,
    string? Country,
    int? TotalEvents = null)
{
    public string Location => IsVirtual
        ? "Virtual"
        : string.Join(", ", new[] { City, Region, Country }.Where(p => !string.IsNullOrWhiteSpace(p)));
}
