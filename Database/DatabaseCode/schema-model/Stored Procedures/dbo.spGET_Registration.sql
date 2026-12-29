SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spGET_Registration]
    @RegistrationID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [EventID],
           [Email],
           [Verified],
           [Payment],
           [Currency]
    FROM [dbo].[Registration]
    WHERE (@RegistrationID IS NULL OR [ID] = @RegistrationID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
