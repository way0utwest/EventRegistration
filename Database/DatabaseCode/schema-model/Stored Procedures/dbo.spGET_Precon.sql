SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spGET_Precon]
    @PreconID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [EventID],
           [Title],
           [Description],
           [PreconDate],
           [Price],
           [EarlyBirdPrice],
           [EarlyBirdEndDate],
           [RegistrationUrl],
           [SortOrder]
    FROM [dbo].[Precons]
    WHERE (@PreconID IS NULL OR [ID] = @PreconID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
