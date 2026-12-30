using System.Text.Json;

namespace EventRegistration.Web.Models;

/// <summary>
/// The one row from web.GetEventBySlug. Child lists arrive as JSON columns; see <see cref="Parse"/>.
/// Dates are local to the event's own time zone.
/// </summary>
public sealed record EventDetailRow(
    int ID,
    int? EventNumber,
    string Slug,
    string Title,
    string? Description,
    DateTime StartDate,
    DateTime EndDate,
    string TimeZoneId,
    bool IsVirtual,
    int? Capacity,
    decimal? LunchPrice,
    string Currency,
    DateTime? Deadline,
    string StatusName,
    string Layout,
    string ColorPrimary,
    string ColorSecondary,
    string ColorButton,
    string ColorLink,
    string? LogoUrl,
    string? RegistrationType,
    string? RegistrationUrl,
    string? PreconRegistrationType,
    string? PreconRegistrationUrl,
    string? SponsorPaymentType,
    string? SponsorPaymentUrl,
    string? SponsorshipPlan,
    string? CallForSpeakersUrl,
    DateTime? CallForSpeakersEndDate,
    string? SessionizeSpeakersUrl,
    string? SessionizeSessionsUrl,
    string? SessionizeScheduleUrl,
    string? VenueName,
    string? AddressLine1,
    string? AddressLine2,
    string? City,
    string? Region,
    string? PostalCode,
    string? Country,
    string? MapUrl,
    string? MapEmbedUrl,
    string? ParkingNotes,
    string? HotelNotes,
    string? LinksJson,
    string? OrganizersJson,
    string? PreconsJson,
    string? SponsorLevelsJson,
    string? TagsJson);

public sealed record EventLink(string LinkType, string Url);

public sealed record EventOrganizer(string Name, string? XHandle, string? LinkedInUrl, string? WebsiteUrl);

public sealed record PreconSpeaker(string Name, string? PhotoUrl, string? Bio);

public sealed record Precon(
    int ID,
    string Title,
    string? Description,
    DateTime? PreconDate,
    decimal? Price,
    decimal? EarlyBirdPrice,
    DateTime? EarlyBirdEndDate,
    string? RegistrationUrl,
    IReadOnlyList<PreconSpeaker>? Speakers);

public sealed record Sponsor(string Name, string? LogoUrl, string? WebsiteUrl);

public sealed record SponsorLevel(
    int ID,
    string Name,
    decimal? Price,
    decimal? EarlyBirdPrice,
    DateTime? EarlyBirdEndDate,
    string? Benefits,
    IReadOnlyList<Sponsor>? Sponsors);

/// <summary>An event page: the event row with its child lists parsed.</summary>
public sealed record EventDetail(
    EventDetailRow Event,
    IReadOnlyList<EventLink> Links,
    IReadOnlyList<EventOrganizer> Organizers,
    IReadOnlyList<Precon> Precons,
    IReadOnlyList<SponsorLevel> SponsorLevels,
    IReadOnlyList<string> Tags)
{
    private static readonly JsonSerializerOptions Json = new(JsonSerializerDefaults.Web);

    public static EventDetail Parse(EventDetailRow row) => new(
        row,
        List<EventLink>(row.LinksJson),
        List<EventOrganizer>(row.OrganizersJson),
        List<Precon>(row.PreconsJson),
        List<SponsorLevel>(row.SponsorLevelsJson),
        List<TagRow>(row.TagsJson).Select(t => t.Name).ToList());

    public bool IsCancelled => string.Equals(Event.StatusName, "Cancelled", StringComparison.OrdinalIgnoreCase);

    public string Location => Event.IsVirtual
        ? "Virtual"
        : string.Join(", ", new[] { Event.City, Event.Region, Event.Country }.Where(p => !string.IsNullOrWhiteSpace(p)));

    public IEnumerable<string> AddressLines => new[]
        {
            Event.AddressLine1,
            Event.AddressLine2,
            string.Join(" ", new[] { string.Join(", ", new[] { Event.City, Event.Region }.Where(p => !string.IsNullOrWhiteSpace(p))), Event.PostalCode }.Where(p => !string.IsNullOrWhiteSpace(p))),
            Event.Country,
        }
        .Where(l => !string.IsNullOrWhiteSpace(l))!;

    public bool HasSponsors => SponsorLevels.Any(l => l.Sponsors is { Count: > 0 });

    public bool HasSponsorshipPlans => SponsorLevels.Any(l => l.Price is not null) || !string.IsNullOrWhiteSpace(Event.SponsorshipPlan);

    private static IReadOnlyList<T> List<T>(string? json) =>
        string.IsNullOrWhiteSpace(json) ? [] : JsonSerializer.Deserialize<List<T>>(json, Json) ?? [];

    private sealed record TagRow(string Name);
}
