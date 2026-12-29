SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spDEL_EventOrganizer]
    @EventOrganizerID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[EventOrganizers]
    WHERE [ID] = @EventOrganizerID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
