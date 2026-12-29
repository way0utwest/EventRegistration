SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spGET_Status]
    @StatusID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [Description],
           [Active]
    FROM [dbo].[Status]
    WHERE (@StatusID IS NULL OR [ID] = @StatusID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
