SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spDEL_EventTag]
    @EventID int,
    @TagID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[EventTags]
    WHERE [EventID] = @EventID AND [TagID] = @TagID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
