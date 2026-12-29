SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spDEL_EventPageSetting]
    @EventID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[EventPageSettings]
    WHERE [EventID] = @EventID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
