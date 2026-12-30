using EventRegistration.Web.Services;

namespace EventRegistration.Tests;

public class BrandHostNameTests
{
    [Theory]
    [InlineData("dayofdata.org", "dayofdata.org")]
    [InlineData("www.DayOfData.org", "dayofdata.org")]
    [InlineData("SQLSaturday.com", "sqlsaturday.com")]
    [InlineData("unknown.example", "unknown.example")]
    [InlineData("dayofdata.org.localhost", "dayofdata.org")]
    [InlineData("www.sqlsaturday.com.localhost", "sqlsaturday.com")]
    public void Uses_the_request_host(string requestHost, string expected) =>
        Assert.Equal(expected, BrandResolver.BrandHostName(requestHost, defaultHostName: "sqlsaturday.com"));

    [Theory]
    [InlineData("localhost")]
    [InlineData("127.0.0.1")]
    [InlineData("[::1]")]
    public void Local_addresses_use_the_default_brand(string requestHost) =>
        Assert.Equal("sqlsaturday.com", BrandResolver.BrandHostName(requestHost, defaultHostName: "SQLSaturday.com"));

    [Fact]
    public void Local_addresses_have_no_brand_without_a_default() =>
        Assert.Null(BrandResolver.BrandHostName("localhost", defaultHostName: ""));
}
