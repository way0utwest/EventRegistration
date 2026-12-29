SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spDEL_UserLinkType]
    @UserLinkTypeID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[tblUserLinkType]
    WHERE [UserLinkTypeID] = @UserLinkTypeID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
