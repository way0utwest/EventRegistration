using EventRegistration.Web.Data;
using EventRegistration.Web.Models;
using EventRegistration.Web.Services;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace EventRegistration.Web.Pages;

public sealed class PastModel(IEventRepository repository, TimeProvider clock) : PageModel
{
    public const int PageSize = 24;

    public IReadOnlyList<EventSummary> Events { get; private set; } = [];

    public int CurrentPage { get; private set; } = 1;

    public int TotalPages { get; private set; } = 1;

    public async Task<IActionResult> OnGetAsync([FromQuery(Name = "p")] int page = 1, CancellationToken cancellationToken = default)
    {
        if (page < 1)
        {
            return RedirectToPage();
        }

        var brand = BrandMiddleware.GetBrand(HttpContext);
        Events = await repository.GetPastEventsAsync(brand.ID, ListingDate.For(clock.GetUtcNow()), page, PageSize, cancellationToken);

        if (Events.Count == 0 && page > 1)
        {
            return NotFound();
        }

        CurrentPage = page;
        var total = Events.Count > 0 ? Events[0].TotalEvents ?? Events.Count : 0;
        TotalPages = Math.Max(1, (int)Math.Ceiling(total / (double)PageSize));
        return Page();
    }
}
