SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spGET_User]
    @UserID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [NAME],
           [email]
    FROM [dbo].[Users]
    WHERE (@UserID IS NULL OR [ID] = @UserID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
