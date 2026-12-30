using EventRegistration.Web.Models;
using EventRegistration.Web.Services;

namespace EventRegistration.Tests;

public class EventVisibilityTests
{
    // Atlanta: 13 March 2027, 08:00 to 17:00 New York time (UTC-5 that day).
    private static EventDetail Event(
        string status = "Published",
        string? registrationType = "eventbrite",
        string? registrationUrl = "https://www.eventbrite.com/e/1",
        DateTime? deadline = null,
        string? cfsUrl = "https://sessionize.com/x/",
        DateTime? cfsEnd = null,
        string? schedule = null,
        string? sessions = null,
        string? sponsorPaymentUrl = null,
        string? sponsorLevelsJson = null,
        string timeZone = "America/New_York")
    {
        var row = new EventDetailRow(
            5, 1167, "2027-03-13-sqlsaturday1167", "Day of Data Atlanta 2027", null,
            new DateTime(2027, 3, 13, 8, 0, 0), new DateTime(2027, 3, 13, 17, 0, 0), timeZone,
            false, 425, 18m, "USD", deadline, status, "poster",
            "#12303B", "#ED4D31", "#F2B544", "#2B5F8C", null,
            registrationType, registrationUrl, null, null, null, sponsorPaymentUrl, null,
            cfsUrl, cfsEnd ?? new DateTime(2027, 1, 24), null, sessions, schedule,
            "Innovation Academy", null, null, "Alpharetta", "GA", null, "USA", null, null, null, null,
            null, null, null, sponsorLevelsJson, null);
        return EventDetail.Parse(row);
    }

    private static DateTimeOffset Utc(int month, int day, int hour, int minute = 0) =>
        new(2027, month, day, hour, minute, 0, TimeSpan.Zero);

    [Fact]
    public void Before_the_event_shows_register_and_call_for_speakers()
    {
        var v = EventVisibility.For(Event(), Utc(1, 10, 12));

        Assert.Equal(EventPhase.Upcoming, v.Phase);
        Assert.True(v.ShowRegister);
        Assert.True(v.ShowCallForSpeakers);
        Assert.Equal("Registration open", v.StatusText);
    }

    [Fact]
    public void Call_for_speakers_stays_open_until_the_end_of_its_last_day_in_event_time()
    {
        // 24 Jan 23:30 in New York is 25 Jan 04:30 UTC: still open.
        Assert.True(EventVisibility.For(Event(), Utc(1, 25, 4, 30)).ShowCallForSpeakers);
        // 25 Jan 00:30 in New York is 05:30 UTC: closed.
        Assert.False(EventVisibility.For(Event(), Utc(1, 25, 5, 30)).ShowCallForSpeakers);
    }

    [Fact]
    public void Event_day_is_today_until_midnight_event_time_then_past()
    {
        // 13 March 23:00 New York (UTC-5) is 14 March 04:00 UTC.
        Assert.Equal(EventPhase.Today, EventVisibility.For(Event(), Utc(3, 14, 4)).Phase);
        Assert.True(EventVisibility.For(Event(), Utc(3, 14, 4)).ShowRegister);

        var after = EventVisibility.For(Event(), Utc(3, 14, 5, 30));
        Assert.Equal(EventPhase.Past, after.Phase);
        Assert.False(after.ShowRegister);
        Assert.False(after.ShowCallForSpeakers);
    }

    [Fact]
    public void Deadline_closes_registration()
    {
        var v = EventVisibility.For(Event(deadline: new DateTime(2027, 3, 1, 23, 59, 0)), Utc(3, 5, 12));

        Assert.False(v.ShowRegister);
        Assert.True(v.RegistrationClosedByDeadline);
        Assert.Equal("Registration closed", v.StatusText);
    }

    [Fact]
    public void No_registration_url_means_not_open_yet()
    {
        var v = EventVisibility.For(Event(registrationType: null, registrationUrl: null), Utc(1, 10, 12));

        Assert.False(v.ShowRegister);
        Assert.Equal("Registration not open yet", v.StatusText);
    }

    [Fact]
    public void Unsafe_registration_url_is_ignored() =>
        Assert.False(EventVisibility.For(Event(registrationUrl: "javascript:alert(1)"), Utc(1, 10, 12)).ShowRegister);

    [Fact]
    public void Cancelled_event_shows_no_actions()
    {
        var v = EventVisibility.For(Event(status: "Cancelled", sponsorPaymentUrl: "https://pay.example/"), Utc(1, 10, 12));

        Assert.Equal(EventPhase.Cancelled, v.Phase);
        Assert.False(v.ShowRegister);
        Assert.False(v.ShowCallForSpeakers);
        Assert.False(v.ShowBecomeSponsor);
    }

    [Theory]
    [InlineData("https://www.zeffy.com/embed/ticketing/day-of-data", true)]
    [InlineData("https://www.zeffy.com/en-US/ticketing/day-of-data", false)]
    [InlineData("https://zeffy.com.evil.example/embed/x", false)]
    [InlineData("http://www.zeffy.com/embed/x", false)]
    public void Only_zeffy_embed_addresses_are_embedded(string url, bool embedded)
    {
        var v = EventVisibility.For(Event(registrationType: "zeffy", registrationUrl: url), Utc(1, 10, 12));

        Assert.True(v.ShowRegister);
        Assert.Equal(embedded, v.ZeffyEmbedUrl is not null);
    }

    [Fact]
    public void Sessions_hide_when_a_schedule_exists()
    {
        Assert.True(EventVisibility.For(Event(sessions: "https://sessionize.com/s"), Utc(1, 10, 12)).ShowSessions);

        var both = EventVisibility.For(Event(sessions: "https://sessionize.com/s", schedule: "https://sessionize.com/g"), Utc(1, 10, 12));
        Assert.True(both.ShowSchedule);
        Assert.False(both.ShowSessions);
    }

    [Fact]
    public void Sponsors_show_only_when_a_level_has_sponsors()
    {
        const string withSponsor = """[{"ID":1,"Name":"Global","Sponsors":[{"Name":"AMD and Microsoft"}]},{"ID":2,"Name":"Gold","Price":1500.0}]""";
        const string plansOnly = """[{"ID":2,"Name":"Gold","Price":1500.0}]""";

        Assert.True(EventVisibility.For(Event(sponsorLevelsJson: withSponsor), Utc(1, 10, 12)).ShowSponsors);
        var plans = EventVisibility.For(Event(sponsorLevelsJson: plansOnly), Utc(1, 10, 12));
        Assert.False(plans.ShowSponsors);
        Assert.True(plans.ShowSponsorshipPlans);
        Assert.False(EventVisibility.For(Event(sponsorLevelsJson: plansOnly), Utc(4, 1, 12)).ShowSponsorshipPlans);
    }

    [Fact]
    public void Unknown_time_zone_falls_back_to_utc() =>
        Assert.Equal(new DateTime(2027, 1, 10, 12, 0, 0), EventVisibility.ToEventTime(Utc(1, 10, 12), "Not/AZone"));
}
