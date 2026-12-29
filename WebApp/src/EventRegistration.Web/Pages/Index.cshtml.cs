using EventRegistration.Web.Data;
using EventRegistration.Web.Models;
using EventRegistration.Web.Services;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace EventRegistration.Web.Pages;

public sealed class IndexModel(IEventRepository repository, TimeProvider clock) : PageModel
{
    public Brand Brand { get; private set; } = null!;

    public IReadOnlyList<EventSummary> Upcoming { get; private set; } = [];

    public IReadOnlyList<EventSummary> Reserved { get; private set; } = [];

    public IReadOnlyList<ExternalEvent> External { get; private set; } = [];

    public async Task OnGetAsync(CancellationToken cancellationToken)
    {
        Brand = BrandMiddleware.GetBrand(HttpContext);
        var asOf = ListingDate.For(clock.GetUtcNow());

        var upcoming = repository.GetUpcomingEventsAsync(Brand.ID, asOf, cancellationToken);
        var reserved = repository.GetReservedEventsAsync(Brand.ID, asOf, cancellationToken);
        var external = repository.GetExternalEventsAsync(Brand.ID, asOf, cancellationToken);
        await Task.WhenAll(upcoming, reserved, external);

        Upcoming = await upcoming;
        Reserved = await reserved;
        External = await external;
    }
}
