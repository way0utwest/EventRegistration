SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_Sponsor]
    @SponsorID int,
    @SponsorLevelID int,
    @Name nvarchar(200),
    @LogoUrl nvarchar(500),
    @WebsiteUrl nvarchar(500),
    @SortOrder smallint
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Sponsors]
    SET [SponsorLevelID] = @SponsorLevelID,
        [Name] = @Name,
        [LogoUrl] = @LogoUrl,
        [WebsiteUrl] = @WebsiteUrl,
        [SortOrder] = @SortOrder
    WHERE [ID] = @SponsorID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
