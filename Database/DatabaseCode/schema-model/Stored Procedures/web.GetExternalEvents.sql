SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [web].[GetExternalEvents]
    @BrandID int,
    @AsOfDate date
AS
BEGIN
    SET NOCOUNT ON;

    SELECT x.ID, x.Name, x.Url, x.LogoUrl, x.StartDate, x.EndDate
    FROM dbo.ExternalEvents AS x
    WHERE x.BrandID = @BrandID
          AND x.EndDate >= @AsOfDate
    ORDER BY x.StartDate, x.ID;
END;
GO
