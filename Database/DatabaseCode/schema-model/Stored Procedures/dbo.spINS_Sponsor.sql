SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_Sponsor]
    @SponsorLevelID int,
    @Name nvarchar(200),
    @LogoUrl nvarchar(500) = NULL,
    @WebsiteUrl nvarchar(500) = NULL,
    @SortOrder smallint = 0
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Sponsors]
    (
        [SponsorLevelID],
        [Name],
        [LogoUrl],
        [WebsiteUrl],
        [SortOrder]
    )
    VALUES
    (
        @SponsorLevelID,
        @Name,
        @LogoUrl,
        @WebsiteUrl,
        @SortOrder
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [SponsorID];
END;
GO
