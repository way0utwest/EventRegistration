SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_Precon]
    @PreconID int,
    @EventID int,
    @Title nvarchar(200),
    @Description nvarchar(max),
    @PreconDate date,
    @Price decimal(10,2),
    @EarlyBirdPrice decimal(10,2),
    @EarlyBirdEndDate date,
    @RegistrationUrl nvarchar(500),
    @SortOrder smallint
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Precons]
    SET [EventID] = @EventID,
        [Title] = @Title,
        [Description] = @Description,
        [PreconDate] = @PreconDate,
        [Price] = @Price,
        [EarlyBirdPrice] = @EarlyBirdPrice,
        [EarlyBirdEndDate] = @EarlyBirdEndDate,
        [RegistrationUrl] = @RegistrationUrl,
        [SortOrder] = @SortOrder
    WHERE [ID] = @PreconID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
