SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_UserLink]
    @UserLinkID int,
    @UserID int,
    @UserLinkTypeID int,
    @LinkValue nvarchar(500),
    @SortOrder smallint
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[tblUserLink]
    SET [UserID] = @UserID,
        [UserLinkTypeID] = @UserLinkTypeID,
        [LinkValue] = @LinkValue,
        [SortOrder] = @SortOrder
    WHERE [UserLinkID] = @UserLinkID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
