using EventRegistration.Web.Services;

namespace EventRegistration.Tests;

public class BrandLinksTests
{
    [Theory]
    [InlineData("https://sqlsaturday.com/coc", "/coc")]
    [InlineData("https://www.sqlsaturday.com/data", "/data")]
    [InlineData("http://SQLSaturday.com/data?x=1#top", "/data?x=1#top")]
    [InlineData("https://sqlsaturday.com", "/")]
    public void Links_to_the_brand_site_become_relative(string url, string expected) =>
        Assert.Equal(expected, BrandLinks.Relative(url, "sqlsaturday.com"));

    [Theory]
    [InlineData("https://dayofdata.org/coc")]
    [InlineData("https://evil-sqlsaturday.com/coc")]
    [InlineData("mailto:admin@sqlsaturday.com")]
    [InlineData("/already/relative")]
    [InlineData(null)]
    public void Other_links_are_unchanged(string? url) =>
        Assert.Equal(url, BrandLinks.Relative(url, "sqlsaturday.com"));
}
