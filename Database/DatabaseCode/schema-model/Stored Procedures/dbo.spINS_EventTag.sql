SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_EventTag]
    @EventID int,
    @TagID int
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[EventTags]
    (
        [EventID],
        [TagID]
    )
    VALUES
    (
        @EventID,
        @TagID
    );
END;
GO
