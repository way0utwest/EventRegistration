SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_UserLink]
    @UserID int,
    @UserLinkTypeID int,
    @LinkValue nvarchar(500),
    @SortOrder smallint = 0
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[tblUserLink]
    (
        [UserID],
        [UserLinkTypeID],
        [LinkValue],
        [SortOrder]
    )
    VALUES
    (
        @UserID,
        @UserLinkTypeID,
        @LinkValue,
        @SortOrder
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [UserLinkID];
END;
GO
