using System.Net;
using System.Text;
using EventRegistration.Web.Data;

namespace EventRegistration.Tests;

public class EventDetailTests
{
    // Shape of a real row from DAB for web.GetEventBySlug, trimmed.
    private const string DabRow = """
        {"value":[{"ID":5,"EventNumber":1167,"Slug":"2027-03-13-sqlsaturday1167","Title":"Day of Data Atlanta 2027",
        "Description":"A free event.","StartDate":"2027-03-13T08:00:00","EndDate":"2027-03-13T17:00:00","TimeZoneId":"America/New_York",
        "IsVirtual":false,"Capacity":425,"LunchPrice":18.0,"Currency":"USD","Deadline":null,"StatusName":"Published","Layout":"poster",
        "ColorPrimary":"#12303B","ColorSecondary":"#ED4D31","ColorButton":"#F2B544","ColorLink":"#2B5F8C","LogoUrl":null,
        "RegistrationType":null,"RegistrationUrl":null,"PreconRegistrationType":null,"PreconRegistrationUrl":null,
        "SponsorPaymentType":null,"SponsorPaymentUrl":null,"SponsorshipPlan":null,
        "CallForSpeakersUrl":"https://sessionize.com/day-of-data-atlanta-2027/","CallForSpeakersEndDate":"2027-01-24T00:00:00",
        "SessionizeSpeakersUrl":null,"SessionizeSessionsUrl":null,"SessionizeScheduleUrl":null,
        "VenueName":"Innovation Academy","AddressLine1":"125 Milton Avenue","AddressLine2":null,"City":"Alpharetta","Region":"GA",
        "PostalCode":"30009","Country":"USA","MapUrl":null,"MapEmbedUrl":null,"ParkingNotes":"Park in the school parking lot.","HotelNotes":null,
        "LinksJson":"[{\"LinkType\":\"website\",\"Url\":\"http:\\/\\/atldata.org\"}]",
        "OrganizersJson":"[{\"Name\":\"Organizing Committee\",\"WebsiteUrl\":\"http:\\/\\/atldata.org\"},{\"Name\":\"Rob Volk\",\"XHandle\":\"sql_r\"}]",
        "PreconsJson":null,
        "SponsorLevelsJson":"[{\"ID\":1,\"Name\":\"Global\",\"Sponsors\":[{\"Name\":\"AMD and Microsoft\",\"WebsiteUrl\":\"https:\\/\\/aka.ms\\/x\"}]},{\"ID\":2,\"Name\":\"Platinum\",\"Price\":2000.00,\"Benefits\":\"Dinner\"}]",
        "TagsJson":"[{\"Name\":\"2027\"},{\"Name\":\"Atlanta\"}]"}]}
        """;

    [Fact]
    public async Task Parses_the_event_row_and_its_json_lists()
    {
        var handler = new StubHandler(DabRow);
        var repository = new EventRepository(new DataApiClient(new HttpClient(handler) { BaseAddress = new Uri("http://dab/api/") }));

        var detail = await repository.GetEventBySlugAsync(2, "2027-03-13-sqlsaturday1167");

        Assert.NotNull(detail);
        Assert.Equal("/api/event-by-slug", handler.LastUri!.AbsolutePath);
        Assert.Contains("BrandID=2", handler.LastUri.Query);
        Assert.Equal(425, detail.Event.Capacity);
        Assert.Equal(18m, detail.Event.LunchPrice);
        Assert.Equal("http://atldata.org", Assert.Single(detail.Links).Url);
        Assert.Equal("sql_r", detail.Organizers[1].XHandle);
        Assert.Empty(detail.Precons);
        Assert.Equal("AMD and Microsoft", detail.SponsorLevels[0].Sponsors![0].Name);
        Assert.Equal(2000m, detail.SponsorLevels[1].Price);
        Assert.Equal(["2027", "Atlanta"], detail.Tags);
        Assert.True(detail.HasSponsors);
        Assert.Equal(["125 Milton Avenue", "Alpharetta, GA 30009", "USA"], detail.AddressLines);
    }

    [Fact]
    public async Task Unknown_slug_is_null()
    {
        var repository = new EventRepository(new DataApiClient(new HttpClient(new StubHandler("""{"value":[]}""")) { BaseAddress = new Uri("http://dab/api/") }));

        Assert.Null(await repository.GetEventBySlugAsync(1, "2027-03-13-sqlsaturday1167"));
    }

    private sealed class StubHandler(string json) : HttpMessageHandler
    {
        public Uri? LastUri { get; private set; }

        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
        {
            LastUri = request.RequestUri;
            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK) { Content = new StringContent(json, Encoding.UTF8, "application/json") });
        }
    }
}
