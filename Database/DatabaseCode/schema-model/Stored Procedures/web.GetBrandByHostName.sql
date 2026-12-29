SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [web].[GetBrandByHostName]
    @HostName varchar(253)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT b.ID, b.Name, b.Slug, b.HostName, b.LogoUrl,
           b.ColorPrimary, b.ColorSecondary, b.ColorButton, b.ColorLink,
           b.ContactEmail, b.PrivacyUrl, b.CodeOfConductUrl
    FROM dbo.Brands AS b
    WHERE b.HostName = @HostName
          AND b.IsActive = 1;
END;
GO
