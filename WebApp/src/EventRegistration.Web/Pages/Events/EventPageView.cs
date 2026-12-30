using EventRegistration.Web.Models;
using EventRegistration.Web.Services;

namespace EventRegistration.Web.Pages.Events;

/// <summary>Everything the layout shell and section partials need.</summary>
public sealed record EventPageView(Brand Brand, EventDetail Detail, EventVisibility Visibility)
{
    public EventDetailRow Event => Detail.Event;

    /// <summary>The sections on this page, in order: anchor id and menu label.</summary>
    public IReadOnlyList<(string Id, string Label)> Sections { get; } = BuildSections(Detail, Visibility);

    public string DateText => Event.StartDate.Date == Event.EndDate.Date
        ? Event.StartDate.ToString("dddd, d MMMM yyyy", System.Globalization.CultureInfo.InvariantCulture)
        : $"{Event.StartDate:d MMMM} to {Event.EndDate.ToString("d MMMM yyyy", System.Globalization.CultureInfo.InvariantCulture)}";

    public string TimeText =>
        $"{Event.StartDate.ToString("h:mm tt", System.Globalization.CultureInfo.InvariantCulture)} to {Event.EndDate.ToString("h:mm tt", System.Globalization.CultureInfo.InvariantCulture)} local time";

    public string? LunchText => Event.LunchPrice is { } price
        ? price == 0 ? "Free" : Money.Format(price, Event.Currency)
        : null;

    private static List<(string, string)> BuildSections(EventDetail d, EventVisibility v)
    {
        var sections = new List<(string, string)> { ("details", "Details") };
        if (v.ShowRegister || v.RegistrationClosedByDeadline) sections.Add(("register", "Register"));
        sections.Add(("location", "Location"));
        if (v.ShowPrecons) sections.Add(("precons", "Pre-cons"));
        if (v.ShowSchedule) sections.Add(("schedule", "Schedule"));
        if (v.ShowSpeakers) sections.Add(("speakers", "Speakers"));
        if (v.ShowSessions) sections.Add(("sessions", "Sessions"));
        if (v.ShowSponsors) sections.Add(("sponsors", "Sponsors"));
        if (v.ShowSponsorshipPlans) sections.Add(("sponsorship", "Sponsorship plans"));
        sections.Add(("contact", "Contact"));
        sections.Add(("conduct", "Code of conduct"));
        sections.Add(("privacy", "Privacy"));
        return sections;
    }
}
