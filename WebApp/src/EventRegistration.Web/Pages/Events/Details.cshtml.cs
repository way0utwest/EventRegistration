using EventRegistration.Web.Data;
using EventRegistration.Web.Services;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace EventRegistration.Web.Pages.Events;

public sealed class DetailsModel(IEventRepository repository, TimeProvider clock) : PageModel
{
    public EventPageView View { get; private set; } = null!;

    public async Task<IActionResult> OnGetAsync(string slug, CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(slug) || slug.Length > 100)
        {
            return NotFound();
        }

        var brand = BrandMiddleware.GetBrand(HttpContext);
        var detail = await repository.GetEventBySlugAsync(brand.ID, slug, cancellationToken);
        if (detail is null)
        {
            return NotFound();
        }

        View = new EventPageView(brand, detail, EventVisibility.For(detail, clock.GetUtcNow()));
        return Page();
    }
}
