SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_EventTag]
    @EventID int,
    @TagID int,
    @NewTagID int
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[EventTags]
    SET [TagID] = @NewTagID
    WHERE [EventID] = @EventID AND [TagID] = @TagID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
