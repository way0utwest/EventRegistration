SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_Brand]
    @Name nvarchar(100),
    @Slug varchar(50),
    @HostName varchar(253),
    @LogoUrl nvarchar(500) = NULL,
    @ColorPrimary char(7),
    @ColorSecondary char(7),
    @ColorButton char(7),
    @ColorLink char(7),
    @ContactEmail nvarchar(300) = NULL,
    @PrivacyUrl nvarchar(500) = NULL,
    @CodeOfConductUrl nvarchar(500) = NULL,
    @IsActive bit = 1
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Brands]
    (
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
    )
    VALUES
    (
        @Name,
        @Slug,
        @HostName,
        @LogoUrl,
        @ColorPrimary,
        @ColorSecondary,
        @ColorButton,
        @ColorLink,
        @ContactEmail,
        @PrivacyUrl,
        @CodeOfConductUrl,
        @IsActive
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [BrandID];
END;
GO
