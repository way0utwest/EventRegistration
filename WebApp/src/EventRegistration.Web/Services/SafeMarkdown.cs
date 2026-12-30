using Markdig;
using Markdig.Syntax;
using Markdig.Syntax.Inlines;

namespace EventRegistration.Web.Services;

/// <summary>
/// Renders Markdown from the database, such as a sponsorship plan. Raw HTML is not rendered,
/// and links and images keep only http, https and mailto addresses.
/// </summary>
public static class SafeMarkdown
{
    private static readonly MarkdownPipeline Pipeline = new MarkdownPipelineBuilder()
        .UseAdvancedExtensions()
        .DisableHtml()
        .Build();

    public static string ToHtml(string? markdown)
    {
        if (string.IsNullOrWhiteSpace(markdown))
        {
            return "";
        }

        var document = Markdown.Parse(markdown, Pipeline);
        foreach (var link in document.Descendants<LinkInline>())
        {
            if (!IsAllowed(link.Url))
            {
                link.Url = "#";
            }
        }

        foreach (var autolink in document.Descendants<AutolinkInline>())
        {
            if (!IsAllowed(autolink.Url) && !autolink.IsEmail)
            {
                autolink.Url = "#";
            }
        }

        return document.ToHtml(Pipeline);
    }

    private static bool IsAllowed(string? url) =>
        url is not null
        && (SafeUrl.IsWeb(url) || url.StartsWith("mailto:", StringComparison.OrdinalIgnoreCase) || url.StartsWith('#'));
}
