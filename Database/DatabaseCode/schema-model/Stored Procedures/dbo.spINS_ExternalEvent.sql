SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_ExternalEvent]
    @BrandID int,
    @Name nvarchar(200),
    @Url nvarchar(500),
    @LogoUrl nvarchar(500) = NULL,
    @StartDate date,
    @EndDate date
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[ExternalEvents]
    (
        [BrandID],
        [Name],
        [Url],
        [LogoUrl],
        [StartDate],
        [EndDate]
    )
    VALUES
    (
        @BrandID,
        @Name,
        @Url,
        @LogoUrl,
        @StartDate,
        @EndDate
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [ExternalEventID];
END;
GO
