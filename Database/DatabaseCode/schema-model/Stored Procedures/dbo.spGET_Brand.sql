SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spGET_Brand]
    @BrandID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [Name],
           [Slug],
           [HostName],
           [LogoUrl],
           [ColorPrimary],
           [ColorSecondary],
           [ColorButton],
           [ColorLink],
           [ContactEmail],
           [PrivacyUrl],
           [CodeOfConductUrl],
           [IsActive]
    FROM [dbo].[Brands]
    WHERE (@BrandID IS NULL OR [ID] = @BrandID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
