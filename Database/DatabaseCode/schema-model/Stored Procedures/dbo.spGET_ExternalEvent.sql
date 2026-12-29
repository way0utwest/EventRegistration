SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spGET_ExternalEvent]
    @ExternalEventID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [BrandID],
           [Name],
           [Url],
           [LogoUrl],
           [StartDate],
           [EndDate]
    FROM [dbo].[ExternalEvents]
    WHERE (@ExternalEventID IS NULL OR [ID] = @ExternalEventID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
