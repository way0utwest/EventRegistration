SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spDEL_UserLink]
    @UserLinkID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[tblUserLink]
    WHERE [UserLinkID] = @UserLinkID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
