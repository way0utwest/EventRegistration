/*
    Brands table and its first two rows: Day of Data and SQL Saturday.
    Run by hand against the EventRegistration dev database.
    This is not a Flyway migration. Flyway Desktop captures the result.
    Safe to run again: it skips anything that already exists.
*/
USE EventRegistration;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

IF OBJECT_ID(N'dbo.Brands', N'U') IS NULL
    CREATE TABLE dbo.Brands
    (
        ID               int IDENTITY(1,1) NOT NULL CONSTRAINT PK_Brands PRIMARY KEY,
        Name             nvarchar(100) NOT NULL,
        Slug             varchar(50)   NOT NULL CONSTRAINT UQ_Brands_Slug UNIQUE,
        HostName         varchar(253)  NOT NULL CONSTRAINT UQ_Brands_HostName UNIQUE,
        LogoUrl          nvarchar(500) NULL,
        ColorPrimary     char(7)       NOT NULL,
        ColorSecondary   char(7)       NOT NULL,
        ColorButton      char(7)       NOT NULL,
        ColorLink        char(7)       NOT NULL,
        ContactEmail     nvarchar(300) NULL,
        PrivacyUrl       nvarchar(500) NULL,
        CodeOfConductUrl nvarchar(500) NULL,
        IsActive         bit           NOT NULL CONSTRAINT DF_Brands_IsActive DEFAULT (1)
    );
GO

-- Colors are the default event layout colors from the Day of Data site.
IF NOT EXISTS (SELECT 1 FROM dbo.Brands WHERE Slug = 'day-of-data')
    INSERT INTO dbo.Brands
        (Name, Slug, HostName, LogoUrl,
         ColorPrimary, ColorSecondary, ColorButton, ColorLink,
         ContactEmail, PrivacyUrl, CodeOfConductUrl)
    VALUES
        (N'Day of Data', 'day-of-data', 'dayofdata.org',
         N'https://dayofdata.org/assets/img/logos/Just_icon_Color.png',
         '#12303B', '#ED4D31', '#F2B544', '#2B5F8C',
         N'admin@sqlsaturday.com', N'https://dayofdata.org/data', N'https://dayofdata.org/coc');

-- SQL Saturday publishes no layout colors, so these copy Day of Data. Change them if needed.
IF NOT EXISTS (SELECT 1 FROM dbo.Brands WHERE Slug = 'sql-saturday')
    INSERT INTO dbo.Brands
        (Name, Slug, HostName, LogoUrl,
         ColorPrimary, ColorSecondary, ColorButton, ColorLink,
         ContactEmail, PrivacyUrl, CodeOfConductUrl)
    VALUES
        (N'SQL Saturday', 'sql-saturday', 'sqlsaturday.com',
         N'https://sqlsaturday.com/assets/img/logos/Just_icon_Color.png',
         '#12303B', '#ED4D31', '#F2B544', '#2B5F8C',
         N'admin@sqlsaturday.com', N'https://sqlsaturday.com/data', N'https://sqlsaturday.com/coc');
GO

SELECT ID, Name, Slug, HostName, IsActive
FROM dbo.Brands
ORDER BY ID;
GO
