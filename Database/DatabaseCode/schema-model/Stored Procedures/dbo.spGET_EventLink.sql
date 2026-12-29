SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spGET_EventLink]
    @EventLinkID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [EventID],
           [LinkType],
           [Url],
           [SortOrder]
    FROM [dbo].[EventLinks]
    WHERE (@EventLinkID IS NULL OR [ID] = @EventLinkID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
