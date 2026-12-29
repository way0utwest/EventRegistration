SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spGET_Event]
    @EventID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [BrandID],
           [EventNumber],
           [Slug],
           [Title],
           [Description],
           [StartDate],
           [EndDate],
           [TimeZoneId],
           [IsVirtual],
           [VenueID],
           [Capacity],
           [LunchPrice],
           [Currency],
           [Deadline],
           [Status]
    FROM [dbo].[Events]
    WHERE (@EventID IS NULL OR [ID] = @EventID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
