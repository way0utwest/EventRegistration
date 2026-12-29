SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spDEL_ExternalEvent]
    @ExternalEventID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[ExternalEvents]
    WHERE [ID] = @ExternalEventID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
