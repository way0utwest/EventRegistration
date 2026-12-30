using System.Text.Encodings.Web;
using EventRegistration.Web.Models;
using Markdig;

namespace EventRegistration.Web.Services;

/// <summary>
/// Renders the brand's own site pages, such as the code of conduct, from Markdown in the Content folder.
/// </summary>
/// <remarks>
/// A brand can override a page with Content/{brand slug}/{page}.md; otherwise Content/{page}.md is used.
/// These tokens are replaced after rendering, HTML-encoded:
/// {{BrandName}}, and {{ContactLink}} (a mailto link, or "the organizers" when the brand has no email).
/// Raw HTML in the Markdown is not rendered.
/// </remarks>
public sealed class SitePages(IWebHostEnvironment environment)
{
    private static readonly MarkdownPipeline Pipeline = new MarkdownPipelineBuilder()
        .UseAdvancedExtensions()
        .DisableHtml()
        .Build();

    public const string CodeOfConduct = "code-of-conduct";
    public const string Privacy = "privacy";

    public async Task<string?> RenderAsync(string page, Brand brand, CancellationToken cancellationToken = default)
    {
        var contentRoot = Path.Combine(environment.ContentRootPath, "Content");
        var path = new[]
            {
                Path.Combine(contentRoot, brand.Slug, $"{page}.md"),
                Path.Combine(contentRoot, $"{page}.md"),
            }
            .FirstOrDefault(File.Exists);

        if (path is null)
        {
            return null;
        }

        var markdown = await File.ReadAllTextAsync(path, cancellationToken);
        return Render(markdown, brand);
    }

    internal static string Render(string markdown, Brand brand)
    {
        var html = Markdown.ToHtml(markdown, Pipeline);
        var encoder = HtmlEncoder.Default;

        var contactLink = string.IsNullOrWhiteSpace(brand.ContactEmail)
            ? "the organizers"
            : $"<a href=\"mailto:{encoder.Encode(brand.ContactEmail)}\">{encoder.Encode(brand.ContactEmail)}</a>";

        return html
            .Replace("{{BrandName}}", encoder.Encode(brand.Name), StringComparison.Ordinal)
            .Replace("{{ContactLink}}", contactLink, StringComparison.Ordinal);
    }
}
