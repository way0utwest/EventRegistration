SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [web].[GetEventBySlug]
    @BrandID int,
    @Slug varchar(100)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @EventID int;

    -- Draft and reserved events have no public page.
    SELECT @EventID = e.ID
    FROM dbo.Events AS e
    INNER JOIN dbo.Status AS s ON s.ID = e.Status
    WHERE e.BrandID = @BrandID
          AND e.Slug = @Slug
          AND s.Description IN ('Published', 'Cancelled');

    -- 1. Event, page settings and venue. Colors fall back to the brand.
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
           v.MapUrl, v.MapEmbedUrl, v.ParkingNotes, v.HotelNotes
    FROM dbo.Events AS e
    INNER JOIN dbo.Brands AS b ON b.ID = e.BrandID
    INNER JOIN dbo.Status AS s ON s.ID = e.Status
    LEFT JOIN dbo.EventPageSettings AS p ON p.EventID = e.ID
    LEFT JOIN dbo.Venues AS v ON v.ID = e.VenueID
    WHERE e.ID = @EventID;

    -- 2. Links
    SELECT l.LinkType, l.Url
    FROM dbo.EventLinks AS l
    WHERE l.EventID = @EventID
    ORDER BY l.SortOrder, l.ID;

    -- 3. Organizers
    SELECT o.Name, o.Email, o.XHandle, o.LinkedInUrl, o.WebsiteUrl
    FROM dbo.EventOrganizers AS o
    WHERE o.EventID = @EventID
    ORDER BY o.SortOrder, o.ID;

    -- 4. Pre-cons
    SELECT pc.ID, pc.Title, pc.Description, pc.PreconDate, pc.Price, pc.EarlyBirdPrice,
           pc.EarlyBirdEndDate, pc.RegistrationUrl
    FROM dbo.Precons AS pc
    WHERE pc.EventID = @EventID
    ORDER BY pc.SortOrder, pc.ID;

    -- 5. Pre-con speakers
    SELECT ps.PreconID, ps.Name, ps.PhotoUrl, ps.Bio
    FROM dbo.PreconSpeakers AS ps
    INNER JOIN dbo.Precons AS pc ON pc.ID = ps.PreconID
    WHERE pc.EventID = @EventID
    ORDER BY pc.SortOrder, pc.ID, ps.SortOrder, ps.ID;

    -- 6. Sponsor levels
    SELECT sl.ID, sl.Name, sl.Price, sl.EarlyBirdPrice, sl.EarlyBirdEndDate, sl.Benefits
    FROM dbo.SponsorLevels AS sl
    WHERE sl.EventID = @EventID
    ORDER BY sl.SortOrder, sl.ID;

    -- 7. Sponsors
    SELECT sp.SponsorLevelID, sp.Name, sp.LogoUrl, sp.WebsiteUrl
    FROM dbo.Sponsors AS sp
    INNER JOIN dbo.SponsorLevels AS sl ON sl.ID = sp.SponsorLevelID
    WHERE sl.EventID = @EventID
    ORDER BY sl.SortOrder, sl.ID, sp.SortOrder, sp.ID;

    -- 8. Tags
    SELECT t.Name
    FROM dbo.EventTags AS et
    INNER JOIN dbo.Tags AS t ON t.ID = et.TagID
    WHERE et.EventID = @EventID
    ORDER BY t.Name;
END;
GO
