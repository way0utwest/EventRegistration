using System.Net;
using System.Text;
using EventRegistration.Web.Data;

namespace EventRegistration.Tests;

public class EventRepositoryTests
{
    private static readonly DateOnly AsOf = new(2026, 12, 29);

    [Fact]
    public async Task Every_event_query_sends_the_brand()
    {
        var handler = new RecordingHandler("""{"value":[]}""");
        var repository = new EventRepository(new DataApiClient(new HttpClient(handler) { BaseAddress = new Uri("http://dab/api/") }));

        await repository.GetUpcomingEventsAsync(7, AsOf);
        await repository.GetReservedEventsAsync(7, AsOf);
        await repository.GetPastEventsAsync(7, AsOf, page: 2, pageSize: 24);
        await repository.GetExternalEventsAsync(7, AsOf);

        Assert.Equal(4, handler.Requests.Count);
        Assert.All(handler.Requests, uri =>
        {
            Assert.Contains("BrandID=7", uri.Query);
            Assert.Contains("AsOfDate=2026-12-29", uri.Query);
        });
        Assert.Equal("/api/past-events", handler.Requests[2].AbsolutePath);
        Assert.Contains("Page=2", handler.Requests[2].Query);
        Assert.Contains("PageSize=24", handler.Requests[2].Query);
    }

    [Fact]
    public async Task Reads_rows_from_the_DAB_value_array()
    {
        const string json = """
            {"value":[{"ID":2,"EventNumber":1165,"Slug":"2026-12-19-sqlsaturday1165","Title":"Day of Data Lima 2026",
            "StartDate":"2026-12-19T08:00:00","EndDate":"2026-12-19T17:00:00","TimeZoneId":"America/Lima","IsVirtual":false,
            "City":"Lima","Region":"Magdalena del Mar","Country":"Peru","TotalEvents":3}]}
            """;
        var repository = new EventRepository(new DataApiClient(new HttpClient(new RecordingHandler(json)) { BaseAddress = new Uri("http://dab/api/") }));

        var rows = await repository.GetPastEventsAsync(2, AsOf, 1, 24);

        var e = Assert.Single(rows);
        Assert.Equal(1165, e.EventNumber);
        Assert.Equal(new DateTime(2026, 12, 19, 8, 0, 0), e.StartDate);
        Assert.Equal(3, e.TotalEvents);
        Assert.Equal("Lima, Magdalena del Mar, Peru", e.Location);
    }

    [Fact]
    public async Task Unknown_host_name_has_no_brand()
    {
        var handler = new RecordingHandler("""{"value":[]}""");
        var repository = new EventRepository(new DataApiClient(new HttpClient(handler) { BaseAddress = new Uri("http://dab/api/") }));

        Assert.Null(await repository.GetBrandByHostNameAsync("evil.example"));
        Assert.Equal("?HostName=evil.example", handler.Requests[0].Query);
    }

    private sealed class RecordingHandler(string json) : HttpMessageHandler
    {
        public List<Uri> Requests { get; } = [];

        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            Requests.Add(request.RequestUri!);
            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK)
            {
                Content = new StringContent(json, Encoding.UTF8, "application/json"),
            });
        }
    }
}
