/*
    Sample data: two upcoming events, to test the home page and event pages.
    Run by hand against the EventRegistration dev database after 01-Brands.sql.
    This is not a Flyway migration and must not go to production.
    Safe to run again: it skips anything that already exists.

    Source pages (read 2026-12-30; the sqlsaturday.com URLs redirect to dayofdata.org):
      #1167 Atlanta   https://dayofdata.org/2027-03-13-dayofdata1167/
      #1166 Richmond  https://dayofdata.org/2027-03-20-dayofdata1166/

    Assumed, not on the pages: start and end times (08:00 to 17:00 local), the time zones,
    the layouts, and the name of the Atlanta global sponsor (taken from its logo file name).
    Registration is "coming soon" on both pages, so neither event has a registration link.
    Sponsor level benefits are shortened, and the pages do not map them cleanly to levels.
    Organizer emails are left out on purpose.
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
IF NOT EXISTS (SELECT 1 FROM dbo.Venues WHERE Name = N'Innovation Academy' AND City = N'Alpharetta')
    INSERT INTO dbo.Venues (Name, AddressLine1, City, Region, PostalCode, Country, ParkingNotes)
    VALUES (N'Innovation Academy', N'125 Milton Avenue', N'Alpharetta', N'GA', N'30009', N'USA',
            N'Park in the school parking lot.');

IF NOT EXISTS (SELECT 1 FROM dbo.Venues WHERE Name = N'Reynolds Community College' AND City = N'Richmond')
    INSERT INTO dbo.Venues (Name, AddressLine1, City, Region, PostalCode, Country)
    VALUES (N'Reynolds Community College', N'1651 E Parham Rd', N'Richmond', N'VA', N'23228', N'USA');

DECLARE @AtlantaVenue int  = (SELECT ID FROM dbo.Venues WHERE Name = N'Innovation Academy' AND City = N'Alpharetta');
DECLARE @RichmondVenue int = (SELECT ID FROM dbo.Venues WHERE Name = N'Reynolds Community College' AND City = N'Richmond');

/* Events */
IF NOT EXISTS (SELECT 1 FROM dbo.Events WHERE BrandID = @BrandID AND EventNumber = 1167)
    INSERT INTO dbo.Events
        (BrandID, EventNumber, Slug, Title, Description, StartDate, EndDate, TimeZoneId,
         IsVirtual, VenueID, Capacity, LunchPrice, Currency, Deadline, Status)
    VALUES
        (@BrandID, 1167, '2027-03-13-sqlsaturday1167', N'Day of Data Atlanta 2027',
         N'A free, all-day event in Alpharetta on data analytics, AI and database administration, with extra sessions for high school and college students.',
         '2027-03-13T08:00:00', '2027-03-13T17:00:00', 'America/New_York',
         0, @AtlantaVenue, 425, 18.00, 'USD', NULL, @Published);

IF NOT EXISTS (SELECT 1 FROM dbo.Events WHERE BrandID = @BrandID AND EventNumber = 1166)
    INSERT INTO dbo.Events
        (BrandID, EventNumber, Slug, Title, Description, StartDate, EndDate, TimeZoneId,
         IsVirtual, VenueID, Capacity, LunchPrice, Currency, Deadline, Status)
    VALUES
        (@BrandID, 1166, '2027-03-20-sqlsaturday1166', N'Day of Data Richmond 2027',
         N'A free Saturday of training for data professionals and students, covering databases, BI, cloud platforms and AI. Lunch is available to buy at the event.',
         '2027-03-20T08:00:00', '2027-03-20T17:00:00', 'America/New_York',
         0, @RichmondVenue, 200, NULL, 'USD', NULL, @Published);

DECLARE @Atlanta int  = (SELECT ID FROM dbo.Events WHERE BrandID = @BrandID AND EventNumber = 1167);
DECLARE @Richmond int = (SELECT ID FROM dbo.Events WHERE BrandID = @BrandID AND EventNumber = 1166);

/* Page settings: registration is not open yet, so no registration type or URL. */
IF NOT EXISTS (SELECT 1 FROM dbo.EventPageSettings WHERE EventID = @Atlanta)
    INSERT INTO dbo.EventPageSettings (EventID, Layout, LogoUrl, CallForSpeakersUrl, CallForSpeakersEndDate)
    VALUES (@Atlanta, 'poster', N'https://dayofdata.org/assets/img/logos/day-of-data-atlanta-dated-color.png',
            N'https://sessionize.com/day-of-data-atlanta-2027/', '2027-01-24');

IF NOT EXISTS (SELECT 1 FROM dbo.EventPageSettings WHERE EventID = @Richmond)
    INSERT INTO dbo.EventPageSettings (EventID, Layout, LogoUrl, CallForSpeakersUrl, CallForSpeakersEndDate)
    VALUES (@Richmond, 'rail', N'https://dayofdata.org/assets/img/logos/DayOfData-Richmond-logo-horizontal.jpg',
            N'https://sessionize.com/dayofdata-rva-2027/', '2027-01-16');

/* Links */
INSERT INTO dbo.EventLinks (EventID, LinkType, Url, SortOrder)
SELECT l.EventID, l.LinkType, l.Url, l.SortOrder
FROM (VALUES (@Atlanta,  'website', N'https://sqlsaturday.com/2027-03-13-sqlsaturday1167/', 1),
             (@Atlanta,  'website', N'http://atldata.org', 2),
             (@Richmond, 'website', N'https://sqlsaturday.com/2027-03-20-sqlsaturday1166/', 1),
             (@Richmond, 'x',       N'https://www.twitter.com/RichmondSQL', 2),
             (@Richmond, 'meetup',  N'https://www.meetup.com/Richmond-SQL-Server-Users-Group/', 3)
     ) AS l (EventID, LinkType, Url, SortOrder)
WHERE NOT EXISTS (SELECT 1 FROM dbo.EventLinks AS x WHERE x.EventID = l.EventID AND x.Url = l.Url);

/* Organizers: names and public handles from the event pages, no emails. */
INSERT INTO dbo.EventOrganizers (EventID, Name, XHandle, WebsiteUrl, SortOrder)
SELECT o.EventID, o.Name, o.XHandle, o.WebsiteUrl, o.SortOrder
FROM (VALUES (@Atlanta, N'Organizing Committee', NULL, N'http://atldata.org', 1),
             (@Atlanta, N'Rob Volk', 'sql_r', NULL, 2),
             (@Atlanta, N'Damu Venkatesan', 'vdamu', NULL, 3),
             (@Atlanta, N'Ed Watson', 'SQLGator', NULL, 4),
             (@Atlanta, N'Shabnam Watson', 'ShbWatson', NULL, 5),
             (@Atlanta, N'Preston Mesarvey', 'prestonm', NULL, 6),
             (@Atlanta, N'Neal Waterstreet', 'NealWaterstreet', NULL, 7),
             (@Atlanta, N'Akshata Revankar', 'ravidya_rev', NULL, 8),
             (@Atlanta, N'Vijay Samavedam', NULL, NULL, 9),
             (@Atlanta, N'Eric Flamm', 'eflamm', NULL, 10),
             (@Atlanta, N'Eric Peterson', NULL, NULL, 11),
             (@Richmond, N'Richmond SQL Users Group', 'RichmondSQL', N'https://www.meetup.com/Richmond-SQL-Server-Users-Group/', 1),
             (@Richmond, N'Rob Baird', NULL, NULL, 2),
             (@Richmond, N'Russell Deyerle', NULL, NULL, 3),
             (@Richmond, N'Az Arunachalam', 'sqlaz', NULL, 4),
             (@Richmond, N'Jamie Wick', 'jamie_wick', NULL, 5)
     ) AS o (EventID, Name, XHandle, WebsiteUrl, SortOrder)
WHERE NOT EXISTS (SELECT 1 FROM dbo.EventOrganizers AS x WHERE x.EventID = o.EventID AND x.Name = o.Name);

/* Sponsor levels. Atlanta also has a Global level, with no price, for its one sponsor. */
INSERT INTO dbo.SponsorLevels (EventID, Name, Price, Benefits, SortOrder)
SELECT s.EventID, s.Name, s.Price, s.Benefits, s.SortOrder
FROM (VALUES (@Atlanta, N'Global', NULL, NULL, 0),
             (@Atlanta, N'Platinum', 2000.00, N'Speaker dinner sponsorship, first choice of table location and a lunch session, plus everything in Gold.', 1),
             (@Atlanta, N'Gold', 1500.00, N'Sponsor table, attendee list (name and email), logo on event emails and the website, raffle item.', 2),
             (@Atlanta, N'Silver', 1000.00, N'Sponsor table, logo on the website, raffle item.', 3),
             (@Atlanta, N'Bronze', 750.00, N'Logo on the website.', 4),
             (@Atlanta, N'Blog', 50.00, N'Link to your website or blog.', 5),
             (@Richmond, N'Platinum', 1600.00, N'One sponsor only. Vendor speaking session and the Friday speaker and volunteer event (2 invitations), plus everything in Gold.', 1),
             (@Richmond, N'Gold', 1200.00, N'Sponsor table with 2 chairs, lunch for 2, prize drawing, registration contact list (include an opt-out link).', 2),
             (@Richmond, N'Silver', 600.00, N'Unattended information table, logo in the program and on the website.', 3),
             (@Richmond, N'Bronze', 250.00, N'Logo on the website, social media mentions and listing in event emails.', 4)
     ) AS s (EventID, Name, Price, Benefits, SortOrder)
WHERE NOT EXISTS (SELECT 1 FROM dbo.SponsorLevels AS x WHERE x.EventID = s.EventID AND x.Name = s.Name);

DECLARE @AtlantaGlobal int = (SELECT ID FROM dbo.SponsorLevels WHERE EventID = @Atlanta AND Name = N'Global');

IF NOT EXISTS (SELECT 1 FROM dbo.Sponsors WHERE SponsorLevelID = @AtlantaGlobal)
    INSERT INTO dbo.Sponsors (SponsorLevelID, Name, LogoUrl, WebsiteUrl, SortOrder)
    VALUES (@AtlantaGlobal, N'AMD and Microsoft',
            N'https://dayofdata.org/assets/img/logos/MSFT-2305-AMD-MSFT%20logo%20lockups_preferred%20spacing_c-gray%20(002).png',
            N'https://aka.ms/AMD_EPYC_RelationalDB', 1);

/* Tags: city, region and year, as the plan describes, plus topics. */
INSERT INTO dbo.Tags (Name)
SELECT t.Name
FROM (VALUES (N'Atlanta'), (N'Georgia'), (N'Richmond'), (N'Virginia'), (N'USA'), (N'2027'), (N'AI'), (N'SQL Server')) AS t (Name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Tags AS x WHERE x.Name = t.Name);

INSERT INTO dbo.EventTags (EventID, TagID)
SELECT et.EventID, tg.ID
FROM (VALUES (@Atlanta, N'Atlanta'), (@Atlanta, N'Georgia'), (@Atlanta, N'USA'), (@Atlanta, N'2027'), (@Atlanta, N'AI'),
             (@Richmond, N'Richmond'), (@Richmond, N'Virginia'), (@Richmond, N'USA'), (@Richmond, N'2027'), (@Richmond, N'SQL Server')
     ) AS et (EventID, TagName)
INNER JOIN dbo.Tags AS tg ON tg.Name = et.TagName
WHERE NOT EXISTS (SELECT 1 FROM dbo.EventTags AS x WHERE x.EventID = et.EventID AND x.TagID = tg.ID);

COMMIT TRANSACTION;
GO

SELECT e.ID, e.EventNumber, e.Slug, e.Title, e.StartDate, v.City, p.Layout,
       (SELECT COUNT(*) FROM dbo.EventOrganizers AS o WHERE o.EventID = e.ID) AS Organizers,
       (SELECT COUNT(*) FROM dbo.SponsorLevels AS s WHERE s.EventID = e.ID) AS SponsorLevels
FROM dbo.Events AS e
INNER JOIN dbo.Brands AS b ON b.ID = e.BrandID
LEFT JOIN dbo.Venues AS v ON v.ID = e.VenueID
LEFT JOIN dbo.EventPageSettings AS p ON p.EventID = e.ID
WHERE b.Slug = 'sql-saturday'
      AND e.EventNumber IN (1166, 1167)
ORDER BY e.StartDate;
GO
