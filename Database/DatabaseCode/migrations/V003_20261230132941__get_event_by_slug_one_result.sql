SET NUMERIC_ROUNDABORT OFF
GO
SET ANSI_PADDING, ANSI_WARNINGS, CONCAT_NULL_YIELDS_NULL, ARITHABORT, QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
PRINT N'Altering [web].[GetEventBySlug]'
GO
/*
    One row for a published or cancelled event: the event, page settings and venue,
    plus one JSON column for each child list. Data API builder returns only the first
    result set, so everything the page needs comes back in this one row.
    A JSON column is NULL when its list is empty. FOR JSON leaves out NULL properties.
*/
ALTER PROCEDURE [web].[GetEventBySlug]
    @BrandID int,
    @Slug varchar(100)
AS
BEGIN
    SET NOCOUNT ON;

    -- Draft and reserved events have no public page. Colors and logo fall back to the brand.
    SELECT e.ID, e.EventNumber, e.Slug, e.Title, e.Description, e.StartDate, e.EndDate, e.TimeZoneId,
           e.IsVirtual, e.Capacity, e.LunchPrice, e.Currency, e.Deadline, s.Description AS StatusName,
           COALESCE(p.Layout, 'poster') AS Layout,
           COALESCE(p.ColorPrimary, b.ColorPrimary) AS ColorPrimary,
           COALESCE(p.ColorSecondary, b.ColorSecondary) AS ColorSecondary,
           COALESCE(p.ColorButton, b.ColorButton) AS ColorButton,
           COALESCE(p.ColorLink, b.ColorLink) AS ColorLink,
           COALESCE(p.LogoUrl, b.LogoUrl) AS LogoUrl,
           p.RegistrationType, p.RegistrationUrl, p.PreconRegistrationType, p.PreconRegistrationUrl,
           p.SponsorPaymentType, p.SponsorPaymentUrl, p.SponsorshipPlan,
           p.CallForSpeakersUrl, p.CallForSpeakersEndDate,
           p.SessionizeSpeakersUrl, p.SessionizeSessionsUrl, p.SessionizeScheduleUrl,
           v.Name AS VenueName, v.AddressLine1, v.AddressLine2, v.City, v.Region, v.PostalCode, v.Country,
           v.MapUrl, v.MapEmbedUrl, v.ParkingNotes, v.HotelNotes,
           (SELECT l.LinkType, l.Url
            FROM dbo.EventLinks AS l
            WHERE l.EventID = e.ID
            ORDER BY l.SortOrder, l.ID
            FOR JSON PATH) AS LinksJson,
           (SELECT o.Name, o.Email, o.XHandle, o.LinkedInUrl, o.WebsiteUrl
            FROM dbo.EventOrganizers AS o
            WHERE o.EventID = e.ID
            ORDER BY o.SortOrder, o.ID
            FOR JSON PATH) AS OrganizersJson,
           (SELECT pc.ID, pc.Title, pc.Description, pc.PreconDate, pc.Price, pc.EarlyBirdPrice,
                   pc.EarlyBirdEndDate, pc.RegistrationUrl,
                   (SELECT ps.Name, ps.PhotoUrl, ps.Bio
                    FROM dbo.PreconSpeakers AS ps
                    WHERE ps.PreconID = pc.ID
                    ORDER BY ps.SortOrder, ps.ID
                    FOR JSON PATH) AS Speakers
            FROM dbo.Precons AS pc
            WHERE pc.EventID = e.ID
            ORDER BY pc.SortOrder, pc.ID
            FOR JSON PATH) AS PreconsJson,
           (SELECT sl.ID, sl.Name, sl.Price, sl.EarlyBirdPrice, sl.EarlyBirdEndDate, sl.Benefits,
                   (SELECT sp.Name, sp.LogoUrl, sp.WebsiteUrl
                    FROM dbo.Sponsors AS sp
                    WHERE sp.SponsorLevelID = sl.ID
                    ORDER BY sp.SortOrder, sp.ID
                    FOR JSON PATH) AS Sponsors
            FROM dbo.SponsorLevels AS sl
            WHERE sl.EventID = e.ID
            ORDER BY sl.SortOrder, sl.ID
            FOR JSON PATH) AS SponsorLevelsJson,
           (SELECT t.Name
            FROM dbo.EventTags AS et
            INNER JOIN dbo.Tags AS t ON t.ID = et.TagID
            WHERE et.EventID = e.ID
            ORDER BY t.Name
            FOR JSON PATH) AS TagsJson
    FROM dbo.Events AS e
    INNER JOIN dbo.Brands AS b ON b.ID = e.BrandID
    INNER JOIN dbo.Status AS s ON s.ID = e.Status
    LEFT JOIN dbo.EventPageSettings AS p ON p.EventID = e.ID
    LEFT JOIN dbo.Venues AS v ON v.ID = e.VenueID
    WHERE e.BrandID = @BrandID
          AND e.Slug = @Slug
          AND s.Description IN ('Published', 'Cancelled');
END;
GO

SET NUMERIC_ROUNDABORT OFF
GO
SET ANSI_PADDING, ANSI_WARNINGS, CONCAT_NULL_YIELDS_NULL, ARITHABORT, QUOTED_IDENTIFIER, ANSI_NULLS, NOCOUNT ON
GO
SET DATEFORMAT YMD
GO
SET XACT_ABORT ON
GO

