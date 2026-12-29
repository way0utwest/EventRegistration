SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_SponsorLevel]
    @SponsorLevelID int,
    @EventID int,
    @Name nvarchar(100),
    @Price decimal(10,2),
    @EarlyBirdPrice decimal(10,2),
    @EarlyBirdEndDate date,
    @Benefits nvarchar(max),
    @SortOrder smallint
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[SponsorLevels]
    SET [EventID] = @EventID,
        [Name] = @Name,
        [Price] = @Price,
        [EarlyBirdPrice] = @EarlyBirdPrice,
        [EarlyBirdEndDate] = @EarlyBirdEndDate,
        [Benefits] = @Benefits,
        [SortOrder] = @SortOrder
    WHERE [ID] = @SponsorLevelID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
