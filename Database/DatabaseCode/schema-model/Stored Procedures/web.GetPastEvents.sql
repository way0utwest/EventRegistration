SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [web].[GetPastEvents]
    @BrandID int,
    @AsOfDate date,
    @Page int = 1,
    @PageSize int = 50
AS
BEGIN
    SET NOCOUNT ON;

    SET @Page = CASE WHEN @Page >= 1 THEN @Page ELSE 1 END;
    SET @PageSize = CASE WHEN @PageSize BETWEEN 1 AND 200 THEN @PageSize ELSE 50 END;

    SELECT e.ID, e.EventNumber, e.Slug, e.Title, e.StartDate, e.EndDate, e.TimeZoneId, e.IsVirtual,
           v.City, v.Region, v.Country,
           COUNT(*) OVER () AS TotalEvents
    FROM dbo.Events AS e
    INNER JOIN dbo.Status AS s ON s.ID = e.Status
    LEFT JOIN dbo.Venues AS v ON v.ID = e.VenueID
    WHERE e.BrandID = @BrandID
          AND s.Description = 'Published'
          AND e.EndDate < @AsOfDate
    ORDER BY e.StartDate DESC, e.ID DESC
    OFFSET (CAST(@Page AS bigint) - 1) * @PageSize ROWS FETCH NEXT @PageSize ROWS ONLY;
END;
GO
