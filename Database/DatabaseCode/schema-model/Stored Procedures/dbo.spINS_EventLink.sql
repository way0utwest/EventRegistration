SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_EventLink]
    @EventID int,
    @LinkType varchar(20),
    @Url nvarchar(500),
    @SortOrder smallint = 0
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[EventLinks]
    (
        [EventID],
        [LinkType],
        [Url],
        [SortOrder]
    )
    VALUES
    (
        @EventID,
        @LinkType,
        @Url,
        @SortOrder
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [EventLinkID];
END;
GO
