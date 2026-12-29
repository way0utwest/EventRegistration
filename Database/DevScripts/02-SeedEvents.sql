/*
    Sample data: three past events from the sqlsaturday.com past events list.
    Run by hand against the EventRegistration dev database after 01-Brands.sql.
    This is not a Flyway migration and must not go to production.
    Safe to run again: it skips anything that already exists.

    Source pages (read 2026-12-29; the sqlsaturday.com URLs redirect to dayofdata.org):
      #1165 Lima      https://dayofdata.org/2026-12-19-dayofdata1165/
      #1162 Houston   https://dayofdata.org/2026-12-05-dayofdata1162/
      #1155 Seattle   https://dayofdata.org/2026-11-13-dayofdata1155/

    Assumed, not on the pages: start and end times (08:00 to 17:00 local),
    and the Lima currency (PEN). All three events were free, so LunchPrice is NULL.
*/
USE EventRegistration;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

DECLARE @BrandID int = (SELECT ID FROM dbo.Brands WHERE Slug = 'sql-saturday');
DECLARE @Published int = (SELECT ID FROM dbo.Status WHERE Description = 'Published');

IF @BrandID IS NULL OR @Published IS NULL
    THROW 50000, 'Run 01-Brands.sql first, and check that Status has a Published row.', 1;

/* Venues */
IF NOT EXISTS (SELECT 1 FROM dbo.Venues WHERE Name = N'Bloom Tower' AND City = N'Lima')
    INSERT INTO dbo.Venues (Name, AddressLine1, City, Region, PostalCode, Country)
    VALUES (N'Bloom Tower', N'Av. Javier Prado Oeste 2501', N'Lima', N'Magdalena del Mar', N'15076', N'Peru');

IF NOT EXISTS (SELECT 1 FROM dbo.Venues WHERE Name = N'Microsoft' AND City = N'Houston')
    INSERT INTO dbo.Venues (Name, AddressLine1, AddressLine2, City, Region, PostalCode, Country)
    VALUES (N'Microsoft', N'750 Town And Country Blvd', N'#1000', N'Houston', N'TX', N'77024', N'USA');

IF NOT EXISTS (SELECT 1 FROM dbo.Venues WHERE Name = N'Seattle Public Library' AND City = N'Seattle')
    INSERT INTO dbo.Venues (Name, AddressLine1, AddressLine2, City, Region, PostalCode, Country)
    VALUES (N'Seattle Public Library', N'1000 4th Ave', N'Auditorium', N'Seattle', N'WA', N'98101', N'USA');

DECLARE @LimaVenue int    = (SELECT ID FROM dbo.Venues WHERE Name = N'Bloom Tower' AND City = N'Lima');
DECLARE @HoustonVenue int = (SELECT ID FROM dbo.Venues WHERE Name = N'Microsoft' AND City = N'Houston');
DECLARE @SeattleVenue int = (SELECT ID FROM dbo.Venues WHERE Name = N'Seattle Public Library' AND City = N'Seattle');

/* Events */
IF NOT EXISTS (SELECT 1 FROM dbo.Events WHERE BrandID = @BrandID AND EventNumber = 1165)
    INSERT INTO dbo.Events
        (BrandID, EventNumber, Slug, Title, Description, StartDate, EndDate, TimeZoneId,
         IsVirtual, VenueID, Capacity, LunchPrice, Currency, Deadline, Status)
    VALUES
        (@BrandID, 1165, '2026-12-19-sqlsaturday1165', N'Day of Data Lima 2026',
         N'A free, all-day community event on the data platform, mainly SQL Server and Azure SQL, run by the local CEC community (formerly SQL PASS Lima).',
         '2026-12-19T08:00:00', '2026-12-19T17:00:00', 'America/Lima',
         0, @LimaVenue, 100, NULL, 'PEN', NULL, @Published);

IF NOT EXISTS (SELECT 1 FROM dbo.Events WHERE BrandID = @BrandID AND EventNumber = 1162)
    INSERT INTO dbo.Events
        (BrandID, EventNumber, Slug, Title, Description, StartDate, EndDate, TimeZoneId,
         IsVirtual, VenueID, Capacity, LunchPrice, Currency, Deadline, Status)
    VALUES
        (@BrandID, 1162, '2026-12-05-sqlsaturday1162', N'Houston Day of Data and AI 2026',
         N'A one-day community technical conference on relational and non-relational databases, administration, analytics, and machine learning and AI, with sessions from beginner to expert.',
         '2026-12-05T08:00:00', '2026-12-05T17:00:00', 'America/Chicago',
         0, @HoustonVenue, NULL, NULL, 'USD', NULL, @Published);

IF NOT EXISTS (SELECT 1 FROM dbo.Events WHERE BrandID = @BrandID AND EventNumber = 1155)
    INSERT INTO dbo.Events
        (BrandID, EventNumber, Slug, Title, Description, StartDate, EndDate, TimeZoneId,
         IsVirtual, VenueID, Capacity, LunchPrice, Currency, Deadline, Status)
    VALUES
        (@BrandID, 1155, '2026-11-13-sqlsaturday1155', N'Seattle Day of Data 2026',
         N'A free one-day community event covering SQL Server, PostgreSQL, Fabric, Databricks and other data topics.',
         '2026-11-13T08:00:00', '2026-11-13T17:00:00', 'America/Los_Angeles',
         0, @SeattleVenue, 300, NULL, 'USD', NULL, @Published);

DECLARE @Lima int    = (SELECT ID FROM dbo.Events WHERE BrandID = @BrandID AND EventNumber = 1165);
DECLARE @Houston int = (SELECT ID FROM dbo.Events WHERE BrandID = @BrandID AND EventNumber = 1162);
DECLARE @Seattle int = (SELECT ID FROM dbo.Events WHERE BrandID = @BrandID AND EventNumber = 1155);

/* Page settings: Luma has no registration type of its own, so Lima uses 'link'. */
IF NOT EXISTS (SELECT 1 FROM dbo.EventPageSettings WHERE EventID = @Lima)
    INSERT INTO dbo.EventPageSettings (EventID, Layout, RegistrationType, RegistrationUrl)
    VALUES (@Lima, 'poster', 'link', N'https://luma.com/dderb4rd');

IF NOT EXISTS (SELECT 1 FROM dbo.EventPageSettings WHERE EventID = @Houston)
    INSERT INTO dbo.EventPageSettings (EventID, Layout, RegistrationType, RegistrationUrl)
    VALUES (@Houston, 'rail', 'eventbrite', N'https://www.eventbrite.com/e/day-of-data-and-ai-houston-tickets-1992652825241');

IF NOT EXISTS (SELECT 1 FROM dbo.EventPageSettings WHERE EventID = @Seattle)
    INSERT INTO dbo.EventPageSettings (EventID, Layout, RegistrationType, RegistrationUrl)
    VALUES (@Seattle, 'tabs', 'eventbrite', N'https://www.eventbrite.com/e/day-of-data-seattle-2026-pg-edition-tickets-2003212567715');

/* Links: the original event page on sqlsaturday.com */
IF NOT EXISTS (SELECT 1 FROM dbo.EventLinks WHERE EventID = @Lima AND LinkType = 'website')
    INSERT INTO dbo.EventLinks (EventID, LinkType, Url, SortOrder)
    VALUES (@Lima, 'website', N'https://sqlsaturday.com/2026-12-19-sqlsaturday1165/', 1);

IF NOT EXISTS (SELECT 1 FROM dbo.EventLinks WHERE EventID = @Houston AND LinkType = 'website')
    INSERT INTO dbo.EventLinks (EventID, LinkType, Url, SortOrder)
    VALUES (@Houston, 'website', N'https://sqlsaturday.com/2026-12-05-sqlsaturday1162/', 1);

IF NOT EXISTS (SELECT 1 FROM dbo.EventLinks WHERE EventID = @Seattle AND LinkType = 'website')
    INSERT INTO dbo.EventLinks (EventID, LinkType, Url, SortOrder)
    VALUES (@Seattle, 'website', N'https://sqlsaturday.com/2026-11-13-sqlsaturday1155/', 1);

/* Tags */
INSERT INTO dbo.Tags (Name)
SELECT t.Name
FROM (VALUES (N'SQL Server'), (N'Azure SQL'), (N'PostgreSQL'), (N'AI'), (N'Fabric'), (N'Databricks')) AS t (Name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Tags AS x WHERE x.Name = t.Name);

INSERT INTO dbo.EventTags (EventID, TagID)
SELECT et.EventID, tg.ID
FROM (VALUES (@Lima, N'SQL Server'), (@Lima, N'Azure SQL'),
             (@Houston, N'SQL Server'), (@Houston, N'AI'),
             (@Seattle, N'SQL Server'), (@Seattle, N'PostgreSQL'), (@Seattle, N'Fabric'), (@Seattle, N'Databricks')
     ) AS et (EventID, TagName)
INNER JOIN dbo.Tags AS tg ON tg.Name = et.TagName
WHERE NOT EXISTS (SELECT 1 FROM dbo.EventTags AS x WHERE x.EventID = et.EventID AND x.TagID = tg.ID);

COMMIT TRANSACTION;
GO

SELECT e.ID, e.EventNumber, e.Slug, e.Title, e.StartDate, v.City, p.RegistrationType
FROM dbo.Events AS e
INNER JOIN dbo.Brands AS b ON b.ID = e.BrandID
LEFT JOIN dbo.Venues AS v ON v.ID = e.VenueID
LEFT JOIN dbo.EventPageSettings AS p ON p.EventID = e.ID
WHERE b.Slug = 'sql-saturday'
ORDER BY e.StartDate DESC;
GO
