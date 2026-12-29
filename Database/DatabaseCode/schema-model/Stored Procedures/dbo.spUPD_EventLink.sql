SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_EventLink]
    @EventLinkID int,
    @EventID int,
    @LinkType varchar(20),
    @Url nvarchar(500),
    @SortOrder smallint
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[EventLinks]
    SET [EventID] = @EventID,
        [LinkType] = @LinkType,
        [Url] = @Url,
        [SortOrder] = @SortOrder
    WHERE [ID] = @EventLinkID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
