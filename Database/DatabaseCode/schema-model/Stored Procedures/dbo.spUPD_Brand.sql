SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_Brand]
    @BrandID int,
    @Name nvarchar(100),
    @Slug varchar(50),
    @HostName varchar(253),
    @LogoUrl nvarchar(500),
    @ColorPrimary char(7),
    @ColorSecondary char(7),
    @ColorButton char(7),
    @ColorLink char(7),
    @ContactEmail nvarchar(300),
    @PrivacyUrl nvarchar(500),
    @CodeOfConductUrl nvarchar(500),
    @IsActive bit
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Brands]
    SET [Name] = @Name,
        [Slug] = @Slug,
        [HostName] = @HostName,
        [LogoUrl] = @LogoUrl,
        [ColorPrimary] = @ColorPrimary,
        [ColorSecondary] = @ColorSecondary,
        [ColorButton] = @ColorButton,
        [ColorLink] = @ColorLink,
        [ContactEmail] = @ContactEmail,
        [PrivacyUrl] = @PrivacyUrl,
        [CodeOfConductUrl] = @CodeOfConductUrl,
        [IsActive] = @IsActive
    WHERE [ID] = @BrandID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
