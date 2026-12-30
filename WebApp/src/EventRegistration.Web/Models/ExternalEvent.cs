namespace EventRegistration.Web.Models;

/// <summary>One row from web.GetExternalEvents.</summary>
public sealed record ExternalEvent(
    int ID,
    string Name,
    string Url,
    string? LogoUrl,
    DateTime StartDate,
    DateTime EndDate);
