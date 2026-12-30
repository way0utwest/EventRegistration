/*
    Sample data: Day of Data Jacksonville 2027 (#1168), the plan's sample event, under the Day of Data brand.
    Run by hand against the EventRegistration dev database after 01-Brands.sql.
    This is not a Flyway migration and must not go to production.
    Safe to run again: it skips anything that already exists.

    Source page (read 2026-12-30): https://dayofdata.org/2027-05-15-dayofdata1168/

    Assumed, not on the page: start and end times (08:00 to 17:00 local) and the time zone.
    The page header says registration is "Open", but its text says it is not open yet and it
    gives no registration link. As the plan says, status comes from the data, so this event
    has no registration URL and the page shows "Registration not open yet".
    The sponsor payment link is not clear from the page, so it is left out.
    Pre-con descriptions and speaker bios are short summaries, not the page's wording.
    Organizer emails are left out on purpose.
*/
USE EventRegistration;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

DECLARE @BrandID int = (SELECT ID FROM dbo.Brands WHERE Slug = 'day-of-data');
DECLARE @Published int = (SELECT ID FROM dbo.Status WHERE Description = 'Published');

IF @BrandID IS NULL OR @Published IS NULL
    THROW 50000, 'Run 01-Brands.sql first, and check that Status has a Published row.', 1;

/* Venue */
IF NOT EXISTS (SELECT 1 FROM dbo.Venues WHERE Name = N'Davis College of Business & Technology, Jacksonville University' AND City = N'Jacksonville')
    INSERT INTO dbo.Venues (Name, AddressLine1, City, Region, PostalCode, Country, MapUrl, ParkingNotes, HotelNotes)
    VALUES (N'Davis College of Business & Technology, Jacksonville University', N'University Oaks Dr',
            N'Jacksonville', N'FL', N'32211', N'USA', N'https://maps.app.goo.gl/32ohcq6gPKeVm4fo6',
            N'Park in the main front lot, leave it at the northwest corner and follow the Day of Data signs to the Davis building. Room details are coming soon.',
            N'Group rate on King and Queen rooms for 13 to 16 May 2027. Book before 1 May 2027 at https://bit.ly/dodhotel2027.');

DECLARE @Venue int = (SELECT ID FROM dbo.Venues WHERE Name = N'Davis College of Business & Technology, Jacksonville University' AND City = N'Jacksonville');

/* Event */
IF NOT EXISTS (SELECT 1 FROM dbo.Events WHERE BrandID = @BrandID AND EventNumber = 1168)
    INSERT INTO dbo.Events
        (BrandID, EventNumber, Slug, Title, Description, StartDate, EndDate, TimeZoneId,
         IsVirtual, VenueID, Capacity, LunchPrice, Currency, Deadline, Status)
    VALUES
        (@BrandID, 1168, '2027-05-15-dayofdata1168', N'Day of Data Jacksonville 2027',
         N'The 19th annual Jacksonville data conference, run by the nonprofit Jax Data. The training day on Saturday 15 May is free, with an optional paid lunch.

Paid pre-cons run the day before, on Friday 14 May.',
         '2027-05-15T08:00:00', '2027-05-15T17:00:00', 'America/New_York',
         0, @Venue, 800, 15.00, 'USD', NULL, @Published);

DECLARE @Jax int = (SELECT ID FROM dbo.Events WHERE BrandID = @BrandID AND EventNumber = 1168);

/* Page settings: Poster layout, Jax Data logo, Sessionize for speakers and sessions, no schedule yet. */
IF NOT EXISTS (SELECT 1 FROM dbo.EventPageSettings WHERE EventID = @Jax)
    INSERT INTO dbo.EventPageSettings
        (EventID, Layout, LogoUrl, CallForSpeakersUrl, CallForSpeakersEndDate,
         SessionizeSpeakersUrl, SessionizeSessionsUrl, SponsorshipPlan)
    VALUES
        (@Jax, 'poster', N'https://dayofdata.org/assets/img/logos/JaxDataLogo600x600.png',
         N'https://sessionize.com/dayofdatajax/', '2027-03-31',
         N'https://sessionize.com/dayofdatajax/', N'https://sessionize.com/dayofdatajax/',
         N'Every level includes a raffle prize worth at least $100. Early-bird prices end 31 January 2027, and payment in full is due by 15 March 2027.

### Premium packages

| Package | Price |
| --- | --- |
| Exclusive event sponsor (early bird only) | $25,000 |
| Interview room | $10,000 ($9,800 early bird) |
| Marquee sponsorship (3 available) | $8,000 |
| Unmanned sponsor booth | $5,000 |

### Add-ons

Priced with Gold / with Platinum.

| Add-on | Price |
| --- | --- |
| Attendee T-shirts | $6,000 / $7,200 |
| Speaker shirts | $5,500 / $6,700 |
| Lunch session (3 spots) | $4,500 / $5,700 |
| Afternoon ice cream | $4,000 / $5,200 |
| After party | $3,800 / $5,000 |
| Speaker party | $3,800 / $5,000 |
| T-shirt cannon | $3,500 / $4,700 |
| Lanyards | $2,900 / $4,100 |
| Breakfast | $2,600 / $3,800 |');

/* Links */
INSERT INTO dbo.EventLinks (EventID, LinkType, Url, SortOrder)
SELECT @Jax, l.LinkType, l.Url, l.SortOrder
FROM (VALUES ('website',  N'http://jaxdata.org', 1),
             ('x',        N'https://www.twitter.com/jax_data', 2),
             ('linkedin', N'https://www.linkedin.com/company/jaxdata', 3)
     ) AS l (LinkType, Url, SortOrder)
WHERE NOT EXISTS (SELECT 1 FROM dbo.EventLinks AS x WHERE x.EventID = @Jax AND x.Url = l.Url);

/* Organizer */
IF NOT EXISTS (SELECT 1 FROM dbo.EventOrganizers WHERE EventID = @Jax AND Name = N'Jeff Taylor')
    INSERT INTO dbo.EventOrganizers (EventID, Name, XHandle, WebsiteUrl, SortOrder)
    VALUES (@Jax, N'Jeff Taylor', 'reviewmydb', N'https://jefftaylor.io', 1);

/* Pre-cons on Friday 14 May */
INSERT INTO dbo.Precons (EventID, Title, Description, PreconDate, Price, EarlyBirdPrice, EarlyBirdEndDate, SortOrder)
SELECT @Jax, p.Title, p.Description, '2027-05-14', 225.00, 199.00, '2027-02-01', p.SortOrder
FROM (VALUES (N'Building Reliable AI Apps and Agents with Azure SQL Database',
              N'Hands-on labs on retrieval-augmented generation, vector and hybrid search, and agent patterns using Azure SQL Database.', 1),
             (N'Watch Brent Tune Databases with AI',
              N'An all-demo day using AI coding tools and the First Responder Kit to diagnose blocking, high CPU and memory problems.', 2)
     ) AS p (Title, Description, SortOrder)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Precons AS x WHERE x.EventID = @Jax AND x.Title = p.Title);

INSERT INTO dbo.PreconSpeakers (PreconID, Name, Bio, SortOrder)
SELECT pc.ID, s.Name, s.Bio, 1
FROM (VALUES (N'Building Reliable AI Apps and Agents with Azure SQL Database', N'David Pless',
              N'Principal program manager on Microsoft''s Azure Data team and a Microsoft Certified Master, with long experience in SQL Server performance, high availability and the cloud.'),
             (N'Watch Brent Tune Databases with AI', N'Brent Ozar',
              N'SQL Server performance consultant based in Las Vegas, working with the platform for more than twenty years.')
     ) AS s (PreconTitle, Name, Bio)
INNER JOIN dbo.Precons AS pc ON pc.EventID = @Jax AND pc.Title = s.PreconTitle
WHERE NOT EXISTS (SELECT 1 FROM dbo.PreconSpeakers AS x WHERE x.PreconID = pc.ID AND x.Name = s.Name);

/* Sponsor levels: regular price, early-bird price until 31 January 2027. No sponsors are named yet. */
INSERT INTO dbo.SponsorLevels (EventID, Name, Price, EarlyBirdPrice, EarlyBirdEndDate, Benefits, SortOrder)
SELECT @Jax, s.Name, s.Price, s.EarlyBirdPrice, '2027-01-31', s.Benefits, s.SortOrder
FROM (VALUES (N'Platinum', 3200.00, 3000.00, N'Everything in Gold, plus the full registration list.', 1),
             (N'Gold',     2000.00, 1800.00, N'Everything in Silver, plus the scanned attendee list with notes.', 2),
             (N'Silver',   1500.00, 1300.00, N'Everything in Bronze, plus a table and two chairs near registration, badge scanning, and a brochure or USB stick in the bag.', 3),
             (N'Bronze',   1000.00,  800.00, N'Logo on attendee shirts, the website and social posts, plus a flyer in the bag.', 4)
     ) AS s (Name, Price, EarlyBirdPrice, Benefits, SortOrder)
WHERE NOT EXISTS (SELECT 1 FROM dbo.SponsorLevels AS x WHERE x.EventID = @Jax AND x.Name = s.Name);

/* Tags */
INSERT INTO dbo.Tags (Name)
SELECT t.Name
FROM (VALUES (N'Jacksonville'), (N'Florida'), (N'USA'), (N'2027'), (N'North America')) AS t (Name)
WHERE NOT EXISTS (SELECT 1 FROM dbo.Tags AS x WHERE x.Name = t.Name);

INSERT INTO dbo.EventTags (EventID, TagID)
SELECT @Jax, tg.ID
FROM dbo.Tags AS tg
WHERE tg.Name IN (N'Jacksonville', N'Florida', N'USA', N'2027', N'North America')
      AND NOT EXISTS (SELECT 1 FROM dbo.EventTags AS x WHERE x.EventID = @Jax AND x.TagID = tg.ID);

COMMIT TRANSACTION;
GO

SELECT e.ID, e.EventNumber, e.Slug, b.Name AS Brand, e.StartDate, v.City,
       (SELECT COUNT(*) FROM dbo.Precons AS p WHERE p.EventID = e.ID) AS Precons,
       (SELECT COUNT(*) FROM dbo.SponsorLevels AS s WHERE s.EventID = e.ID) AS SponsorLevels
FROM dbo.Events AS e
INNER JOIN dbo.Brands AS b ON b.ID = e.BrandID
LEFT JOIN dbo.Venues AS v ON v.ID = e.VenueID
WHERE b.Slug = 'day-of-data'
ORDER BY e.StartDate;
GO
