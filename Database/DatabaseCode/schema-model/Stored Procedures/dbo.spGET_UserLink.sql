SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spGET_UserLink]
    @UserLinkID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [UserLinkID],
           [UserID],
           [UserLinkTypeID],
           [LinkValue],
           [SortOrder]
    FROM [dbo].[tblUserLink]
    WHERE (@UserLinkID IS NULL OR [UserLinkID] = @UserLinkID)
    ORDER BY [UserLinkID]
    OPTION (RECOMPILE);
END;
GO
