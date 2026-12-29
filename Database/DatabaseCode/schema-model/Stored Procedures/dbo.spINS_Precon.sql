SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_Precon]
    @EventID int,
    @Title nvarchar(200),
    @Description nvarchar(max) = NULL,
    @PreconDate date = NULL,
    @Price decimal(10,2) = NULL,
    @EarlyBirdPrice decimal(10,2) = NULL,
    @EarlyBirdEndDate date = NULL,
    @RegistrationUrl nvarchar(500) = NULL,
    @SortOrder smallint = 0
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Precons]
    (
        [EventID],
        [Title],
        [Description],
        [PreconDate],
        [Price],
        [EarlyBirdPrice],
        [EarlyBirdEndDate],
        [RegistrationUrl],
        [SortOrder]
    )
    VALUES
    (
        @EventID,
        @Title,
        @Description,
        @PreconDate,
        @Price,
        @EarlyBirdPrice,
        @EarlyBirdEndDate,
        @RegistrationUrl,
        @SortOrder
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [PreconID];
END;
GO
