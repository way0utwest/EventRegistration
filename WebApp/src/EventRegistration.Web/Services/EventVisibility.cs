using EventRegistration.Web.Models;

namespace EventRegistration.Web.Services;

public enum EventPhase
{
    Upcoming,
    Today,
    Past,
    Cancelled,
}

/// <summary>
/// What an event page shows and when. Every date rule uses the event's own time zone.
/// </summary>
public sealed class EventVisibility
{
    private EventVisibility(EventDetail detail, DateTime localNow)
    {
        var e = detail.Event;
        LocalNow = localNow;

        var dayEnded = localNow >= e.EndDate.Date.AddDays(1);
        Phase = detail.IsCancelled ? EventPhase.Cancelled
            : dayEnded ? EventPhase.Past
            : localNow >= e.StartDate.Date ? EventPhase.Today
            : EventPhase.Upcoming;

        var open = Phase is EventPhase.Upcoming or EventPhase.Today;
        var deadlinePassed = e.Deadline is { } deadline && localNow >= deadline;

        RegistrationClosedByDeadline = open && deadlinePassed;
        ShowRegister = open && !deadlinePassed && SafeUrl.IsWeb(e.RegistrationUrl);
        ZeffyEmbedUrl = ShowRegister && string.Equals(e.RegistrationType, "zeffy", StringComparison.OrdinalIgnoreCase)
            ? SafeUrl.ZeffyEmbed(e.RegistrationUrl)
            : null;

        ShowCallForSpeakers = open
            && SafeUrl.IsWeb(e.CallForSpeakersUrl)
            && (e.CallForSpeakersEndDate is null || localNow < e.CallForSpeakersEndDate.Value.Date.AddDays(1));

        ShowSchedule = SafeUrl.IsWeb(e.SessionizeScheduleUrl);
        ShowSessions = SafeUrl.IsWeb(e.SessionizeSessionsUrl) && !ShowSchedule;
        ShowSpeakers = SafeUrl.IsWeb(e.SessionizeSpeakersUrl);
        ShowPrecons = detail.Precons.Count > 0;
        ShowSponsors = detail.HasSponsors;
        ShowSponsorshipPlans = open && detail.HasSponsorshipPlans;
        ShowBecomeSponsor = open && SafeUrl.IsWeb(e.SponsorPaymentUrl);
    }

    public DateTime LocalNow { get; }

    public EventPhase Phase { get; }

    public bool ShowRegister { get; }

    /// <summary>The Zeffy form to embed, only for an https://www.zeffy.com/embed/ address.</summary>
    public string? ZeffyEmbedUrl { get; }

    public bool RegistrationClosedByDeadline { get; }

    public bool ShowCallForSpeakers { get; }

    public bool ShowSchedule { get; }

    public bool ShowSessions { get; }

    public bool ShowSpeakers { get; }

    public bool ShowPrecons { get; }

    public bool ShowSponsors { get; }

    public bool ShowSponsorshipPlans { get; }

    public bool ShowBecomeSponsor { get; }

    public string StatusText => Phase switch
    {
        EventPhase.Cancelled => "Cancelled",
        EventPhase.Past => "This event has ended",
        EventPhase.Today => "Happening today",
        _ when ShowRegister => "Registration open",
        _ when RegistrationClosedByDeadline => "Registration closed",
        _ => "Registration not open yet",
    };

    public static EventVisibility For(EventDetail detail, DateTimeOffset utcNow) =>
        new(detail, ToEventTime(utcNow, detail.Event.TimeZoneId));

    /// <summary>Converts to the event's local time. An unknown time zone falls back to UTC.</summary>
    internal static DateTime ToEventTime(DateTimeOffset utcNow, string timeZoneId) =>
        TimeZoneInfo.TryFindSystemTimeZoneById(timeZoneId, out var zone)
            ? TimeZoneInfo.ConvertTime(utcNow, zone).DateTime
            : utcNow.UtcDateTime;
}
