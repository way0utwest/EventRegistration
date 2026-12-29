namespace EventRegistration.Web.Services;

public sealed class BrandOptions
{
    public const string SectionName = "Brands";

    /// <summary>
    /// Host name of the brand to show when the site is opened as localhost, such as sqlsaturday.com.
    /// Leave empty to return 404 for localhost.
    /// </summary>
    public string DefaultHostName { get; set; } = "";
}
