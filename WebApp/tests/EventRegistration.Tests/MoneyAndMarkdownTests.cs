using EventRegistration.Web.Services;

namespace EventRegistration.Tests;

public class MoneyAndMarkdownTests
{
    [Theory]
    [InlineData(18, "USD", "$18")]
    [InlineData(1500, "USD", "$1,500")]
    [InlineData(12.5, "EUR", "€12.50")]
    [InlineData(25, "PEN", "25 PEN")]
    public void Formats_prices(decimal amount, string currency, string expected) =>
        Assert.Equal(expected, Money.Format(amount, currency));

    [Fact]
    public void Markdown_keeps_safe_links() =>
        Assert.Contains("<a href=\"https://example.com\">plan</a>", SafeMarkdown.ToHtml("[plan](https://example.com)"));

    [Fact]
    public void Markdown_drops_script_links_and_html()
    {
        var html = SafeMarkdown.ToHtml("[click](javascript:alert(1)) <script>alert(1)</script>");

        Assert.DoesNotContain("javascript:", html);
        Assert.DoesNotContain("<script>", html);
        Assert.Contains("href=\"#\"", html);
    }
}
