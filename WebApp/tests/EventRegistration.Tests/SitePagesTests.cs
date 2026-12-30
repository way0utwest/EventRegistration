using EventRegistration.Web.Models;
using EventRegistration.Web.Services;

namespace EventRegistration.Tests;

public class SitePagesTests
{
    private static Brand BrandWith(string name, string? email) =>
        new(2, name, "sql-saturday", "sqlsaturday.com", null, "#12303B", "#ED4D31", "#F2B544", "#2B5F8C", email, null, null);

    [Fact]
    public void Fills_in_the_brand_name_and_contact_link()
    {
        var html = SitePages.Render("Email {{ContactLink}} about {{BrandName}}.", BrandWith("SQL Saturday", "admin@sqlsaturday.com"));

        Assert.Contains("<a href=\"mailto:admin@sqlsaturday.com\">admin@sqlsaturday.com</a>", html);
        Assert.Contains("about SQL Saturday.", html);
    }

    [Fact]
    public void Falls_back_when_the_brand_has_no_email() =>
        Assert.Contains("Email the organizers.", SitePages.Render("Email {{ContactLink}}.", BrandWith("SQL Saturday", null)));

    [Fact]
    public void Encodes_brand_values() =>
        Assert.Contains("A &amp; B&lt;script&gt;", SitePages.Render("{{BrandName}}", BrandWith("A & B<script>", null)));

    [Fact]
    public void Does_not_render_raw_html() =>
        Assert.DoesNotContain("<script>", SitePages.Render("<script>alert(1)</script>", BrandWith("X", null)));

    [Theory]
    [InlineData(SitePages.CodeOfConduct)]
    [InlineData(SitePages.Privacy)]
    public void Default_pages_ship_with_the_app(string page) =>
        Assert.True(File.Exists(Path.Combine(AppContext.BaseDirectory, "Content", $"{page}.md")), $"Content/{page}.md is not in the build output.");
}
