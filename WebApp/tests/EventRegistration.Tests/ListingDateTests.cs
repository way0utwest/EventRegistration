using EventRegistration.Web.Services;

namespace EventRegistration.Tests;

public class ListingDateTests
{
    [Fact]
    public void Stays_on_the_previous_day_until_the_day_has_ended_everywhere()
    {
        // 2026-12-20 06:00 UTC is still 2026-12-19 in Hawaii and at UTC-12.
        var now = new DateTimeOffset(2026, 12, 20, 6, 0, 0, TimeSpan.Zero);
        Assert.Equal(new DateOnly(2026, 12, 19), ListingDate.For(now));
    }

    [Fact]
    public void Moves_on_at_noon_UTC()
    {
        var now = new DateTimeOffset(2026, 12, 20, 12, 0, 0, TimeSpan.Zero);
        Assert.Equal(new DateOnly(2026, 12, 20), ListingDate.For(now));
    }
}
