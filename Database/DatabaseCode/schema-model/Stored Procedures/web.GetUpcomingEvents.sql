SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [web].[GetUpcomingEvents]
    @BrandID int,
    @AsOfDate date
AS
BEGIN
    SET NOCOUNT ON;

    SELECT e.ID, e.EventNumber, e.Slug, e.Title, e.StartDate, e.EndDate, e.TimeZoneId, e.IsVirtual,
           v.City, v.Region, v.Country
    FROM dbo.Events AS e
    INNER JOIN dbo.Status AS s ON s.ID = e.Status
    LEFT JOIN dbo.Venues AS v ON v.ID = e.VenueID
    WHERE e.BrandID = @BrandID
          AND s.Description = 'Published'
          AND e.EndDate >= @AsOfDate
    ORDER BY e.StartDate, e.ID;
END;
GO
