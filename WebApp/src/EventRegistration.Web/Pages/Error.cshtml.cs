using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace EventRegistration.Web.Pages;

[ResponseCache(Duration = 0, Location = ResponseCacheLocation.None, NoStore = true)]
[IgnoreAntiforgeryToken]
public sealed class ErrorModel : PageModel
{
    public string Heading { get; private set; } = "Something went wrong";

    public string Message { get; private set; } = "Please try again in a few minutes.";

    public void OnGet(int? code)
    {
        if (code == StatusCodes.Status404NotFound)
        {
            Heading = "Page not found";
            Message = "We couldn't find that page.";
        }
    }
}
