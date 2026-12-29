SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_UserLinkType]
    @UserLinkTypeID int,
    @Name nvarchar(50),
    @UrlPrefix nvarchar(200),
    @SortOrder smallint,
    @IsActive bit
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[tblUserLinkType]
    SET [Name] = @Name,
        [UrlPrefix] = @UrlPrefix,
        [SortOrder] = @SortOrder,
        [IsActive] = @IsActive
    WHERE [UserLinkTypeID] = @UserLinkTypeID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
