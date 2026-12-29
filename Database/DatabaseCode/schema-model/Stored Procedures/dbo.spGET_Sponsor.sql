SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spGET_Sponsor]
    @SponsorID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [SponsorLevelID],
           [Name],
           [LogoUrl],
           [WebsiteUrl],
           [SortOrder]
    FROM [dbo].[Sponsors]
    WHERE (@SponsorID IS NULL OR [ID] = @SponsorID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
