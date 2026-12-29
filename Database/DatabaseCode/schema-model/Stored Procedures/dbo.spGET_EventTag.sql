SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spGET_EventTag]
    @EventID int = NULL,
    @TagID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [EventID],
           [TagID]
    FROM [dbo].[EventTags]
    WHERE (@EventID IS NULL OR [EventID] = @EventID)
          AND (@TagID IS NULL OR [TagID] = @TagID)
    ORDER BY [EventID], [TagID]
    OPTION (RECOMPILE);
END;
GO
