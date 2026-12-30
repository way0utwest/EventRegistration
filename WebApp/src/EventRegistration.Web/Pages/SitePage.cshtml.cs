using EventRegistration.Web.Services;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace EventRegistration.Web.Pages;

/// <summary>
/// The brand's code of conduct (/coc) and privacy notice (/data).
/// These paths match the CodeOfConductUrl and PrivacyUrl stored for each brand.
/// </summary>
public sealed class SitePageModel(SitePages sitePages) : PageModel
{
    private static readonly Dictionary<string, (string Page, string Heading)> Pages = new(StringComparer.OrdinalIgnoreCase)
    {
        ["coc"] = (SitePages.CodeOfConduct, "Code of conduct"),
        ["data"] = (SitePages.Privacy, "Privacy"),
    };

    public string Heading { get; private set; } = "";

    public string Html { get; private set; } = "";

    public async Task<IActionResult> OnGetAsync(string slug, CancellationToken cancellationToken)
    {
        if (!Pages.TryGetValue(slug, out var page))
        {
            return NotFound();
        }

        var html = await sitePages.RenderAsync(page.Page, BrandMiddleware.GetBrand(HttpContext), cancellationToken);
        if (html is null)
        {
            return NotFound();
        }

        Heading = page.Heading;
        Html = html;
        return Page();
    }
}
