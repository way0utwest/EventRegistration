using EventRegistration.Web.Services;

namespace EventRegistration.Tests;

public class SafeUrlTests
{
    [Theory]
    [InlineData("https://dayofdata.org/", true)]
    [InlineData("http://atldata.org", true)]
    [InlineData("javascript:alert(1)", false)]
    [InlineData("data:text/html,x", false)]
    [InlineData("/relative", false)]
    [InlineData("", false)]
    [InlineData(null, false)]
    public void Only_web_addresses_pass(string? url, bool ok) => Assert.Equal(ok, SafeUrl.IsWeb(url));

    [Theory]
    [InlineData("sql_r", "https://x.com/sql_r")]
    [InlineData("@RichmondSQL", "https://x.com/RichmondSQL")]
    [InlineData("bad handle", null)]
    [InlineData("\"><script>", null)]
    [InlineData("averyveryverylonghandle", null)]
    public void X_handles_become_profile_links(string handle, string? expected) => Assert.Equal(expected, SafeUrl.XProfile(handle));

    [Theory]
    [InlineData("https://www.google.com/maps/embed?pb=abc", true)]
    [InlineData("https://www.google.com/search?q=x", false)]
    [InlineData("https://evil.example/maps/embed", false)]
    public void Only_google_map_embeds_pass(string url, bool ok) => Assert.Equal(ok, SafeUrl.MapEmbed(url) is not null);
}
