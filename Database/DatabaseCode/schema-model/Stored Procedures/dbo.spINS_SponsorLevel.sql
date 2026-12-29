SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_SponsorLevel]
    @EventID int,
    @Name nvarchar(100),
    @Price decimal(10,2) = NULL,
    @EarlyBirdPrice decimal(10,2) = NULL,
    @EarlyBirdEndDate date = NULL,
    @Benefits nvarchar(max) = NULL,
    @SortOrder smallint = 0
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[SponsorLevels]
    (
        [EventID],
        [Name],
        [Price],
        [EarlyBirdPrice],
        [EarlyBirdEndDate],
        [Benefits],
        [SortOrder]
    )
    VALUES
    (
        @EventID,
        @Name,
        @Price,
        @EarlyBirdPrice,
        @EarlyBirdEndDate,
        @Benefits,
        @SortOrder
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [SponsorLevelID];
END;
GO
