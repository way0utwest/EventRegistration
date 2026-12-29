SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_ExternalEvent]
    @ExternalEventID int,
    @BrandID int,
    @Name nvarchar(200),
    @Url nvarchar(500),
    @LogoUrl nvarchar(500),
    @StartDate date,
    @EndDate date
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[ExternalEvents]
    SET [BrandID] = @BrandID,
        [Name] = @Name,
        [Url] = @Url,
        [LogoUrl] = @LogoUrl,
        [StartDate] = @StartDate,
        [EndDate] = @EndDate
    WHERE [ID] = @ExternalEventID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
