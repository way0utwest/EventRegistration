SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_UserLinkType]
    @UserLinkTypeID int,
    @Name nvarchar(50),
    @UrlPrefix nvarchar(200) = NULL,
    @SortOrder smallint = 0,
    @IsActive bit = 1
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[tblUserLinkType]
    (
        [UserLinkTypeID],
        [Name],
        [UrlPrefix],
        [SortOrder],
        [IsActive]
    )
    VALUES
    (
        @UserLinkTypeID,
        @Name,
        @UrlPrefix,
        @SortOrder,
        @IsActive
    );
END;
GO
