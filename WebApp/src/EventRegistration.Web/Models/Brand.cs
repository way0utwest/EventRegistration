namespace EventRegistration.Web.Models;

/// <summary>One row from web.GetBrandByHostName.</summary>
public sealed record Brand(
    int ID,
    string Name,
    string Slug,
    string HostName,
    string? LogoUrl,
    string ColorPrimary,
    string ColorSecondary,
    string ColorButton,
    string ColorLink,
    string? ContactEmail,
    string? PrivacyUrl,
    string? CodeOfConductUrl);
