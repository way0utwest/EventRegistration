namespace EventRegistration.Web.Services;

/// <summary>
/// The date passed as @AsOfDate to the listing procedures.
/// </summary>
/// <remarks>
/// Event dates are local to each event, and the procedures compare them with a plain date.
/// Using the date at UTC-12, the last time zone to finish a day, keeps an event listed as
/// upcoming until its day has ended everywhere. Rules for a single event, such as whether
/// registration is open, belong in EventVisibility and use the event's own time zone.
/// </remarks>
public static class ListingDate
{
    private static readonly TimeSpan LatestOffset = TimeSpan.FromHours(-12);

    public static DateOnly For(DateTimeOffset now) => DateOnly.FromDateTime(now.ToOffset(LatestOffset).DateTime);
}
