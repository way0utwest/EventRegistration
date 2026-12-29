SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spGET_EventOrganizer]
    @EventOrganizerID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [EventID],
           [Name],
           [Email],
           [XHandle],
           [LinkedInUrl],
           [WebsiteUrl],
           [SortOrder]
    FROM [dbo].[EventOrganizers]
    WHERE (@EventOrganizerID IS NULL OR [ID] = @EventOrganizerID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
