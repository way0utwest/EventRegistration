SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spGET_SponsorLevel]
    @SponsorLevelID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [EventID],
           [Name],
           [Price],
           [EarlyBirdPrice],
           [EarlyBirdEndDate],
           [Benefits],
           [SortOrder]
    FROM [dbo].[SponsorLevels]
    WHERE (@SponsorLevelID IS NULL OR [ID] = @SponsorLevelID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
