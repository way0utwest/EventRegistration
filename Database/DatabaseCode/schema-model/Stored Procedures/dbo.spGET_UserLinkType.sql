SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spGET_UserLinkType]
    @UserLinkTypeID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [UserLinkTypeID],
           [Name],
           [UrlPrefix],
           [SortOrder],
           [IsActive]
    FROM [dbo].[tblUserLinkType]
    WHERE (@UserLinkTypeID IS NULL OR [UserLinkTypeID] = @UserLinkTypeID)
    ORDER BY [UserLinkTypeID]
    OPTION (RECOMPILE);
END;
GO
