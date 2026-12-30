using System.Net;
using System.Text;
using EventRegistration.Web.Data;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.TestHost;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;

namespace EventRegistration.Tests;

/// <summary>
/// Phase 1 "done when": the Jacksonville page shows the right sections before and after its date,
/// and brands stay separate. The whole app runs in memory against a fake Data API builder that
/// serves Jacksonville's real DAB response (Fixtures/jacksonville-1168.json), with a fixed clock.
/// The event is 15 May 2027 in New York (UTC-4 in May); pre-cons are 14 May.
/// </summary>
public class JacksonvillePageTests
{
    private const string Path = "/events/2027-05-15-dayofdata1168";

    private static async Task<(HttpStatusCode Status, string Html)> GetAsync(DateTimeOffset utcNow, string host = "dayofdata.org", string path = Path)
    {
        await using var factory = new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.UseEnvironment("Production");
            builder.ConfigureTestServices(services =>
            {
                services.RemoveAll<TimeProvider>();
                services.AddSingleton<TimeProvider>(new FixedClock(utcNow));
                services.AddHttpClient<DataApiClient>().ConfigurePrimaryHttpMessageHandler(() => new FakeDataApi());
            });
        });

        using var client = factory.CreateClient(new WebApplicationFactoryClientOptions { AllowAutoRedirect = false });
        using var request = new HttpRequestMessage(HttpMethod.Get, path);
        request.Headers.Host = host;
        using var response = await client.SendAsync(request);
        return (response.StatusCode, await response.Content.ReadAsStringAsync());
    }

    private static DateTimeOffset Utc(int month, int day, int hour, int minute = 0) => new(2027, month, day, hour, minute, 0, TimeSpan.Zero);

    [Fact]
    public async Task In_January_shows_call_for_speakers_and_early_bird_prices()
    {
        var (status, html) = await GetAsync(Utc(1, 15, 15));

        Assert.Equal(HttpStatusCode.OK, status);
        Assert.Contains("<h1>Day of Data Jacksonville 2027</h1>", html);
        Assert.Contains("Registration not open yet", html);   // the source page's "Open" is not trusted: no registration link
        Assert.DoesNotContain("id=\"register\"", html);
        Assert.Contains(">Call for speakers</a>", html);
        Assert.Contains("id=\"precons\"", html);
        Assert.Contains("Early bird $199 until 1 February", html);
        Assert.Contains("id=\"speakers\"", html);
        Assert.Contains("id=\"sessions\"", html);              // no schedule yet, so sessions show
        Assert.DoesNotContain("id=\"schedule\"", html);
        Assert.DoesNotContain("id=\"sponsors\"", html);        // levels exist, but no sponsors are named
        Assert.Contains("id=\"sponsorship\"", html);
        Assert.Contains("$3,000 until 31 January", html);
        Assert.Contains("<table>", html);                     // the premium packages Markdown table
        Assert.Contains("Interview room", html);
        Assert.Contains("Lunch $15", html);
        Assert.Contains("800 places", html);
        Assert.Contains("https://x.com/reviewmydb", html);
    }

    [Fact]
    public async Task In_April_the_call_for_speakers_and_early_bird_prices_are_gone()
    {
        var (_, html) = await GetAsync(Utc(4, 10, 15));

        Assert.Contains("Registration not open yet", html);
        Assert.DoesNotContain(">Call for speakers</a>", html);
        Assert.DoesNotContain("Early bird", html);
        Assert.DoesNotContain("until 31 January", html);
        Assert.Contains("id=\"sponsorship\"", html);
        Assert.Contains("id=\"precons\"", html);
    }

    [Fact]
    public async Task Event_day_lasts_until_midnight_in_Jacksonville()
    {
        // 03:59 UTC on 16 May is 23:59 on 15 May in New York.
        var (_, lastMinute) = await GetAsync(Utc(5, 16, 3, 59));
        Assert.Contains("Happening today", lastMinute);
        Assert.Contains("id=\"sponsorship\"", lastMinute);
    }

    [Fact]
    public async Task After_the_event_shows_it_has_ended_and_hides_actions()
    {
        // 04:00 UTC on 16 May is midnight in New York.
        var (status, html) = await GetAsync(Utc(5, 16, 4));

        Assert.Equal(HttpStatusCode.OK, status);
        Assert.Contains("This event has ended", html);
        Assert.DoesNotContain("class=\"button", html);
        Assert.DoesNotContain("id=\"sponsorship\"", html);
        Assert.DoesNotContain("Register for this pre-con", html);
        Assert.Contains("id=\"location\"", html);
        Assert.Contains("id=\"precons\"", html);
        Assert.Contains("id=\"contact\"", html);
    }

    [Fact]
    public async Task Another_brand_cannot_open_it()
    {
        // SQL Saturday resolves as a brand (its home page works), but Jacksonville is not its event.
        var (home, homeHtml) = await GetAsync(Utc(1, 15, 15), host: "sqlsaturday.com", path: "/");
        Assert.Equal(HttpStatusCode.OK, home);
        Assert.Contains("SQL Saturday events", homeHtml);

        var (status, _) = await GetAsync(Utc(1, 15, 15), host: "sqlsaturday.com");
        Assert.Equal(HttpStatusCode.NotFound, status);
    }

    [Fact]
    public async Task Unknown_host_is_not_found()
    {
        var (status, _) = await GetAsync(Utc(1, 15, 15), host: "evil.example");
        Assert.Equal(HttpStatusCode.NotFound, status);
    }

    [Fact]
    public async Task Pages_send_a_content_security_policy()
    {
        await using var factory = new WebApplicationFactory<Program>().WithWebHostBuilder(b =>
            b.ConfigureTestServices(s => s.AddHttpClient<DataApiClient>().ConfigurePrimaryHttpMessageHandler(() => new FakeDataApi())));
        using var client = factory.CreateClient();
        using var request = new HttpRequestMessage(HttpMethod.Get, Path);
        request.Headers.Host = "dayofdata.org";
        using var response = await client.SendAsync(request);

        var csp = Assert.Single(response.Headers.GetValues("Content-Security-Policy"));
        Assert.Contains("frame-src https://www.zeffy.com https://www.google.com", csp);
    }

    private sealed class FixedClock(DateTimeOffset now) : TimeProvider
    {
        public override DateTimeOffset GetUtcNow() => now;
    }

    /// <summary>Answers like DAB: Day of Data is brand 1 and owns Jacksonville; SQL Saturday is brand 2 with no such event.</summary>
    private sealed class FakeDataApi : HttpMessageHandler
    {
        private static readonly string Fixtures = System.IO.Path.Combine(AppContext.BaseDirectory, "Fixtures");
        private const string Empty = """{"value":[]}""";

        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            var uri = request.RequestUri!;
            var query = Uri.UnescapeDataString(uri.Query);
            var json = uri.AbsolutePath switch
            {
                "/api/brand-by-host" when query.Contains("HostName=dayofdata.org") => File.ReadAllText(System.IO.Path.Combine(Fixtures, "brand-dayofdata.json")),
                "/api/brand-by-host" when query.Contains("HostName=sqlsaturday.com") =>
                    File.ReadAllText(System.IO.Path.Combine(Fixtures, "brand-dayofdata.json"))
                        .Replace("\"ID\": 1", "\"ID\": 2").Replace("Day of Data", "SQL Saturday").Replace("dayofdata.org", "sqlsaturday.com"),
                "/api/event-by-slug" when query.Contains("BrandID=1") && query.Contains("Slug=2027-05-15-dayofdata1168") =>
                    File.ReadAllText(System.IO.Path.Combine(Fixtures, "jacksonville-1168.json")),
                _ => Empty,
            };

            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK)
            {
                Content = new StringContent(json, Encoding.UTF8, "application/json"),
            });
        }
    }
}
