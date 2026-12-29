SET NUMERIC_ROUNDABORT OFF
GO
SET ANSI_PADDING, ANSI_WARNINGS, CONCAT_NULL_YIELDS_NULL, ARITHABORT, QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
PRINT N'Creating role web_app'
GO
IF DATABASE_PRINCIPAL_ID(N'web_app') IS NULL
CREATE ROLE [web_app]
AUTHORIZATION [dbo]
GO
PRINT N'Creating schemas'
GO
IF SCHEMA_ID(N'web') IS NULL
EXEC sp_executesql N'CREATE SCHEMA [web]
AUTHORIZATION [dbo]'
GO
PRINT N'Creating [dbo].[Brands]'
GO
CREATE TABLE [dbo].[Brands]
(
[ID] [int] NOT NULL IDENTITY(1, 1),
[Name] [nvarchar] (100) NOT NULL,
[Slug] [varchar] (50) NOT NULL,
[HostName] [varchar] (253) NOT NULL,
[LogoUrl] [nvarchar] (500) NULL,
[ColorPrimary] [char] (7) NOT NULL,
[ColorSecondary] [char] (7) NOT NULL,
[ColorButton] [char] (7) NOT NULL,
[ColorLink] [char] (7) NOT NULL,
[ContactEmail] [nvarchar] (300) NULL,
[PrivacyUrl] [nvarchar] (500) NULL,
[CodeOfConductUrl] [nvarchar] (500) NULL,
[IsActive] [bit] NOT NULL CONSTRAINT [DF_Brands_IsActive] DEFAULT ((1))
)
GO
PRINT N'Creating primary key [PK_Brands] on [dbo].[Brands]'
GO
ALTER TABLE [dbo].[Brands] ADD CONSTRAINT [PK_Brands] PRIMARY KEY CLUSTERED ([ID])
GO
PRINT N'Adding constraints to [dbo].[Brands]'
GO
ALTER TABLE [dbo].[Brands] ADD CONSTRAINT [UQ_Brands_HostName] UNIQUE NONCLUSTERED ([HostName])
GO
PRINT N'Adding constraints to [dbo].[Brands]'
GO
ALTER TABLE [dbo].[Brands] ADD CONSTRAINT [UQ_Brands_Slug] UNIQUE NONCLUSTERED ([Slug])
GO
PRINT N'Creating [dbo].[EventLinks]'
GO
CREATE TABLE [dbo].[EventLinks]
(
[ID] [int] NOT NULL IDENTITY(1, 1),
[EventID] [int] NOT NULL,
[LinkType] [varchar] (20) NOT NULL,
[Url] [nvarchar] (500) NOT NULL,
[SortOrder] [smallint] NOT NULL CONSTRAINT [DF_EventLinks_SortOrder] DEFAULT ((0))
)
GO
PRINT N'Creating primary key [PK_EventLinks] on [dbo].[EventLinks]'
GO
ALTER TABLE [dbo].[EventLinks] ADD CONSTRAINT [PK_EventLinks] PRIMARY KEY CLUSTERED ([ID])
GO
PRINT N'Creating index [IX_EventLinks_EventID] on [dbo].[EventLinks]'
GO
CREATE NONCLUSTERED INDEX [IX_EventLinks_EventID] ON [dbo].[EventLinks] ([EventID])
GO
PRINT N'Creating [dbo].[EventOrganizers]'
GO
CREATE TABLE [dbo].[EventOrganizers]
(
[ID] [int] NOT NULL IDENTITY(1, 1),
[EventID] [int] NOT NULL,
[Name] [nvarchar] (200) NOT NULL,
[Email] [nvarchar] (300) NULL,
[XHandle] [varchar] (50) NULL,
[LinkedInUrl] [nvarchar] (500) NULL,
[WebsiteUrl] [nvarchar] (500) NULL,
[SortOrder] [smallint] NOT NULL CONSTRAINT [DF_EventOrganizers_SortOrder] DEFAULT ((0))
)
GO
PRINT N'Creating primary key [PK_EventOrganizers] on [dbo].[EventOrganizers]'
GO
ALTER TABLE [dbo].[EventOrganizers] ADD CONSTRAINT [PK_EventOrganizers] PRIMARY KEY CLUSTERED ([ID])
GO
PRINT N'Creating index [IX_EventOrganizers_EventID] on [dbo].[EventOrganizers]'
GO
CREATE NONCLUSTERED INDEX [IX_EventOrganizers_EventID] ON [dbo].[EventOrganizers] ([EventID])
GO
PRINT N'Creating [dbo].[EventPageSettings]'
GO
CREATE TABLE [dbo].[EventPageSettings]
(
[EventID] [int] NOT NULL,
[Layout] [varchar] (10) NOT NULL CONSTRAINT [DF_EventPageSettings_Layout] DEFAULT ('poster'),
[ColorPrimary] [char] (7) NULL,
[ColorSecondary] [char] (7) NULL,
[ColorButton] [char] (7) NULL,
[ColorLink] [char] (7) NULL,
[LogoUrl] [nvarchar] (500) NULL,
[RegistrationType] [varchar] (10) NULL,
[RegistrationUrl] [nvarchar] (500) NULL,
[PreconRegistrationType] [varchar] (10) NULL,
[PreconRegistrationUrl] [nvarchar] (500) NULL,
[SponsorPaymentType] [varchar] (10) NULL,
[SponsorPaymentUrl] [nvarchar] (500) NULL,
[SponsorshipPlan] [nvarchar] (max) NULL,
[CallForSpeakersUrl] [nvarchar] (500) NULL,
[CallForSpeakersEndDate] [date] NULL,
[SessionizeSpeakersUrl] [nvarchar] (500) NULL,
[SessionizeSessionsUrl] [nvarchar] (500) NULL,
[SessionizeScheduleUrl] [nvarchar] (500) NULL
)
GO
PRINT N'Creating primary key [PK_EventPageSettings] on [dbo].[EventPageSettings]'
GO
ALTER TABLE [dbo].[EventPageSettings] ADD CONSTRAINT [PK_EventPageSettings] PRIMARY KEY CLUSTERED ([EventID])
GO
PRINT N'Creating [dbo].[Events]'
GO
CREATE TABLE [dbo].[Events]
(
[ID] [int] NOT NULL IDENTITY(1, 1),
[BrandID] [int] NOT NULL,
[EventNumber] [int] NULL,
[Slug] [varchar] (100) NOT NULL,
[Title] [nvarchar] (200) NOT NULL,
[Description] [nvarchar] (max) NULL,
[StartDate] [datetime2] (0) NOT NULL,
[EndDate] [datetime2] (0) NOT NULL,
[TimeZoneId] [varchar] (50) NOT NULL,
[IsVirtual] [bit] NOT NULL CONSTRAINT [DF_Events_IsVirtual] DEFAULT ((0)),
[VenueID] [int] NULL,
[Capacity] [smallint] NULL,
[LunchPrice] [decimal] (10, 2) NULL,
[Currency] [char] (3) NOT NULL CONSTRAINT [DF_Events_Currency] DEFAULT ('USD'),
[Deadline] [datetime2] (0) NULL,
[Status] [int] NOT NULL
)
GO
PRINT N'Creating primary key [PK_Events] on [dbo].[Events]'
GO
ALTER TABLE [dbo].[Events] ADD CONSTRAINT [PK_Events] PRIMARY KEY CLUSTERED ([ID])
GO
PRINT N'Creating index [UX_Events_Brand_EventNumber] on [dbo].[Events]'
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_Events_Brand_EventNumber] ON [dbo].[Events] ([BrandID], [EventNumber]) WHERE ([EventNumber] IS NOT NULL)
GO
PRINT N'Adding constraints to [dbo].[Events]'
GO
ALTER TABLE [dbo].[Events] ADD CONSTRAINT [UQ_Events_Brand_Slug] UNIQUE NONCLUSTERED ([BrandID], [Slug])
GO
PRINT N'Creating index [IX_Events_Brand_Status_StartDate] on [dbo].[Events]'
GO
CREATE NONCLUSTERED INDEX [IX_Events_Brand_Status_StartDate] ON [dbo].[Events] ([BrandID], [Status], [StartDate]) INCLUDE ([EndDate], [EventNumber], [Slug], [Title])
GO
PRINT N'Creating index [IX_Events_VenueID] on [dbo].[Events]'
GO
CREATE NONCLUSTERED INDEX [IX_Events_VenueID] ON [dbo].[Events] ([VenueID])
GO
PRINT N'Creating [dbo].[Precons]'
GO
CREATE TABLE [dbo].[Precons]
(
[ID] [int] NOT NULL IDENTITY(1, 1),
[EventID] [int] NOT NULL,
[Title] [nvarchar] (200) NOT NULL,
[Description] [nvarchar] (max) NULL,
[PreconDate] [date] NULL,
[Price] [decimal] (10, 2) NULL,
[EarlyBirdPrice] [decimal] (10, 2) NULL,
[EarlyBirdEndDate] [date] NULL,
[RegistrationUrl] [nvarchar] (500) NULL,
[SortOrder] [smallint] NOT NULL CONSTRAINT [DF_Precons_SortOrder] DEFAULT ((0))
)
GO
PRINT N'Creating primary key [PK_Precons] on [dbo].[Precons]'
GO
ALTER TABLE [dbo].[Precons] ADD CONSTRAINT [PK_Precons] PRIMARY KEY CLUSTERED ([ID])
GO
PRINT N'Creating index [IX_Precons_EventID] on [dbo].[Precons]'
GO
CREATE NONCLUSTERED INDEX [IX_Precons_EventID] ON [dbo].[Precons] ([EventID])
GO
PRINT N'Creating [dbo].[PreconSpeakers]'
GO
CREATE TABLE [dbo].[PreconSpeakers]
(
[ID] [int] NOT NULL IDENTITY(1, 1),
[PreconID] [int] NOT NULL,
[Name] [nvarchar] (200) NOT NULL,
[PhotoUrl] [nvarchar] (500) NULL,
[Bio] [nvarchar] (max) NULL,
[SortOrder] [smallint] NOT NULL CONSTRAINT [DF_PreconSpeakers_SortOrder] DEFAULT ((0))
)
GO
PRINT N'Creating primary key [PK_PreconSpeakers] on [dbo].[PreconSpeakers]'
GO
ALTER TABLE [dbo].[PreconSpeakers] ADD CONSTRAINT [PK_PreconSpeakers] PRIMARY KEY CLUSTERED ([ID])
GO
PRINT N'Creating index [IX_PreconSpeakers_PreconID] on [dbo].[PreconSpeakers]'
GO
CREATE NONCLUSTERED INDEX [IX_PreconSpeakers_PreconID] ON [dbo].[PreconSpeakers] ([PreconID])
GO
PRINT N'Creating [dbo].[SponsorLevels]'
GO
CREATE TABLE [dbo].[SponsorLevels]
(
[ID] [int] NOT NULL IDENTITY(1, 1),
[EventID] [int] NOT NULL,
[Name] [nvarchar] (100) NOT NULL,
[Price] [decimal] (10, 2) NULL,
[EarlyBirdPrice] [decimal] (10, 2) NULL,
[EarlyBirdEndDate] [date] NULL,
[Benefits] [nvarchar] (max) NULL,
[SortOrder] [smallint] NOT NULL CONSTRAINT [DF_SponsorLevels_SortOrder] DEFAULT ((0))
)
GO
PRINT N'Creating primary key [PK_SponsorLevels] on [dbo].[SponsorLevels]'
GO
ALTER TABLE [dbo].[SponsorLevels] ADD CONSTRAINT [PK_SponsorLevels] PRIMARY KEY CLUSTERED ([ID])
GO
PRINT N'Creating index [IX_SponsorLevels_EventID] on [dbo].[SponsorLevels]'
GO
CREATE NONCLUSTERED INDEX [IX_SponsorLevels_EventID] ON [dbo].[SponsorLevels] ([EventID])
GO
PRINT N'Creating [dbo].[Sponsors]'
GO
CREATE TABLE [dbo].[Sponsors]
(
[ID] [int] NOT NULL IDENTITY(1, 1),
[SponsorLevelID] [int] NOT NULL,
[Name] [nvarchar] (200) NOT NULL,
[LogoUrl] [nvarchar] (500) NULL,
[WebsiteUrl] [nvarchar] (500) NULL,
[SortOrder] [smallint] NOT NULL CONSTRAINT [DF_Sponsors_SortOrder] DEFAULT ((0))
)
GO
PRINT N'Creating primary key [PK_Sponsors] on [dbo].[Sponsors]'
GO
ALTER TABLE [dbo].[Sponsors] ADD CONSTRAINT [PK_Sponsors] PRIMARY KEY CLUSTERED ([ID])
GO
PRINT N'Creating index [IX_Sponsors_SponsorLevelID] on [dbo].[Sponsors]'
GO
CREATE NONCLUSTERED INDEX [IX_Sponsors_SponsorLevelID] ON [dbo].[Sponsors] ([SponsorLevelID])
GO
PRINT N'Creating [dbo].[Status]'
GO
CREATE TABLE [dbo].[Status]
(
[ID] [int] NOT NULL,
[Description] [varchar] (50) NOT NULL,
[Active] [bit] NOT NULL
)
GO
PRINT N'Creating primary key [PK_Status] on [dbo].[Status]'
GO
ALTER TABLE [dbo].[Status] ADD CONSTRAINT [PK_Status] PRIMARY KEY CLUSTERED ([ID])
GO
PRINT N'Creating [dbo].[Venues]'
GO
CREATE TABLE [dbo].[Venues]
(
[ID] [int] NOT NULL IDENTITY(1, 1),
[Name] [nvarchar] (200) NOT NULL,
[AddressLine1] [nvarchar] (200) NULL,
[AddressLine2] [nvarchar] (200) NULL,
[City] [nvarchar] (100) NULL,
[Region] [nvarchar] (100) NULL,
[PostalCode] [nvarchar] (20) NULL,
[Country] [nvarchar] (100) NULL,
[MapUrl] [nvarchar] (500) NULL,
[MapEmbedUrl] [nvarchar] (500) NULL,
[ParkingNotes] [nvarchar] (max) NULL,
[HotelNotes] [nvarchar] (max) NULL
)
GO
PRINT N'Creating primary key [PK_Venues] on [dbo].[Venues]'
GO
ALTER TABLE [dbo].[Venues] ADD CONSTRAINT [PK_Venues] PRIMARY KEY CLUSTERED ([ID])
GO
PRINT N'Creating [dbo].[EventTags]'
GO
CREATE TABLE [dbo].[EventTags]
(
[EventID] [int] NOT NULL,
[TagID] [int] NOT NULL
)
GO
PRINT N'Creating primary key [PK_EventTags] on [dbo].[EventTags]'
GO
ALTER TABLE [dbo].[EventTags] ADD CONSTRAINT [PK_EventTags] PRIMARY KEY CLUSTERED ([EventID], [TagID])
GO
PRINT N'Creating index [IX_EventTags_TagID] on [dbo].[EventTags]'
GO
CREATE NONCLUSTERED INDEX [IX_EventTags_TagID] ON [dbo].[EventTags] ([TagID])
GO
PRINT N'Creating [dbo].[Tags]'
GO
CREATE TABLE [dbo].[Tags]
(
[ID] [int] NOT NULL IDENTITY(1, 1),
[Name] [nvarchar] (100) NOT NULL
)
GO
PRINT N'Creating primary key [PK_Tags] on [dbo].[Tags]'
GO
ALTER TABLE [dbo].[Tags] ADD CONSTRAINT [PK_Tags] PRIMARY KEY CLUSTERED ([ID])
GO
PRINT N'Adding constraints to [dbo].[Tags]'
GO
ALTER TABLE [dbo].[Tags] ADD CONSTRAINT [UQ_Tags_Name] UNIQUE NONCLUSTERED ([Name])
GO
PRINT N'Creating [dbo].[ExternalEvents]'
GO
CREATE TABLE [dbo].[ExternalEvents]
(
[ID] [int] NOT NULL IDENTITY(1, 1),
[BrandID] [int] NOT NULL,
[Name] [nvarchar] (200) NOT NULL,
[Url] [nvarchar] (500) NOT NULL,
[LogoUrl] [nvarchar] (500) NULL,
[StartDate] [date] NOT NULL,
[EndDate] [date] NOT NULL
)
GO
PRINT N'Creating primary key [PK_ExternalEvents] on [dbo].[ExternalEvents]'
GO
ALTER TABLE [dbo].[ExternalEvents] ADD CONSTRAINT [PK_ExternalEvents] PRIMARY KEY CLUSTERED ([ID])
GO
PRINT N'Creating index [IX_ExternalEvents_Brand_EndDate] on [dbo].[ExternalEvents]'
GO
CREATE NONCLUSTERED INDEX [IX_ExternalEvents_Brand_EndDate] ON [dbo].[ExternalEvents] ([BrandID], [EndDate])
GO
PRINT N'Creating [dbo].[spDEL_Brand]'
GO
CREATE PROCEDURE [dbo].[spDEL_Brand]
    @BrandID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[Brands]
    WHERE [ID] = @BrandID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spDEL_Event]'
GO
CREATE PROCEDURE [dbo].[spDEL_Event]
    @EventID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[Events]
    WHERE [ID] = @EventID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spDEL_EventLink]'
GO
CREATE PROCEDURE [dbo].[spDEL_EventLink]
    @EventLinkID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[EventLinks]
    WHERE [ID] = @EventLinkID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spDEL_EventOrganizer]'
GO
CREATE PROCEDURE [dbo].[spDEL_EventOrganizer]
    @EventOrganizerID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[EventOrganizers]
    WHERE [ID] = @EventOrganizerID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spDEL_EventPageSetting]'
GO
CREATE PROCEDURE [dbo].[spDEL_EventPageSetting]
    @EventID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[EventPageSettings]
    WHERE [EventID] = @EventID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spDEL_EventTag]'
GO
CREATE PROCEDURE [dbo].[spDEL_EventTag]
    @EventID int,
    @TagID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[EventTags]
    WHERE [EventID] = @EventID AND [TagID] = @TagID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spDEL_ExternalEvent]'
GO
CREATE PROCEDURE [dbo].[spDEL_ExternalEvent]
    @ExternalEventID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[ExternalEvents]
    WHERE [ID] = @ExternalEventID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spDEL_Precon]'
GO
CREATE PROCEDURE [dbo].[spDEL_Precon]
    @PreconID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[Precons]
    WHERE [ID] = @PreconID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spDEL_PreconSpeaker]'
GO
CREATE PROCEDURE [dbo].[spDEL_PreconSpeaker]
    @PreconSpeakerID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[PreconSpeakers]
    WHERE [ID] = @PreconSpeakerID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[Registration]'
GO
CREATE TABLE [dbo].[Registration]
(
[ID] [int] NOT NULL,
[EventID] [int] NOT NULL,
[Email] [varchar] (50) NOT NULL,
[Verified] [bit] NOT NULL,
[Payment] [numeric] (4, 4) NOT NULL,
[Currency] [int] NOT NULL
)
GO
PRINT N'Creating primary key [PK__EventReg__3214EC27AFCE2E34] on [dbo].[Registration]'
GO
ALTER TABLE [dbo].[Registration] ADD CONSTRAINT [PK__EventReg__3214EC27AFCE2E34] PRIMARY KEY CLUSTERED ([ID])
GO
PRINT N'Creating [dbo].[spDEL_Registration]'
GO
CREATE PROCEDURE [dbo].[spDEL_Registration]
    @RegistrationID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[Registration]
    WHERE [ID] = @RegistrationID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spDEL_Sponsor]'
GO
CREATE PROCEDURE [dbo].[spDEL_Sponsor]
    @SponsorID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[Sponsors]
    WHERE [ID] = @SponsorID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spDEL_SponsorLevel]'
GO
CREATE PROCEDURE [dbo].[spDEL_SponsorLevel]
    @SponsorLevelID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[SponsorLevels]
    WHERE [ID] = @SponsorLevelID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spDEL_Status]'
GO
CREATE PROCEDURE [dbo].[spDEL_Status]
    @StatusID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[Status]
    WHERE [ID] = @StatusID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spDEL_Tag]'
GO
CREATE PROCEDURE [dbo].[spDEL_Tag]
    @TagID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[Tags]
    WHERE [ID] = @TagID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[Users]'
GO
CREATE TABLE [dbo].[Users]
(
[ID] [int] NOT NULL,
[NAME] [varchar] (100) NOT NULL,
[email] [varchar] (300) NOT NULL
)
GO
PRINT N'Creating primary key [PK__Users__3214EC27F558AF19] on [dbo].[Users]'
GO
ALTER TABLE [dbo].[Users] ADD CONSTRAINT [PK__Users__3214EC27F558AF19] PRIMARY KEY CLUSTERED ([ID])
GO
PRINT N'Creating [dbo].[spDEL_User]'
GO
CREATE PROCEDURE [dbo].[spDEL_User]
    @UserID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[Users]
    WHERE [ID] = @UserID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spDEL_Venue]'
GO
CREATE PROCEDURE [dbo].[spDEL_Venue]
    @VenueID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[Venues]
    WHERE [ID] = @VenueID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spGET_Brand]'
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
PRINT N'Creating [dbo].[spGET_Event]'
GO
CREATE PROCEDURE [dbo].[spGET_Event]
    @EventID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [BrandID],
           [EventNumber],
           [Slug],
           [Title],
           [Description],
           [StartDate],
           [EndDate],
           [TimeZoneId],
           [IsVirtual],
           [VenueID],
           [Capacity],
           [LunchPrice],
           [Currency],
           [Deadline],
           [Status]
    FROM [dbo].[Events]
    WHERE (@EventID IS NULL OR [ID] = @EventID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
PRINT N'Creating [dbo].[spGET_EventLink]'
GO
CREATE PROCEDURE [dbo].[spGET_EventLink]
    @EventLinkID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [EventID],
           [LinkType],
           [Url],
           [SortOrder]
    FROM [dbo].[EventLinks]
    WHERE (@EventLinkID IS NULL OR [ID] = @EventLinkID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
PRINT N'Creating [dbo].[spGET_EventOrganizer]'
GO
CREATE PROCEDURE [dbo].[spGET_EventOrganizer]
    @EventOrganizerID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [EventID],
           [Name],
           [Email],
           [XHandle],
           [LinkedInUrl],
           [WebsiteUrl],
           [SortOrder]
    FROM [dbo].[EventOrganizers]
    WHERE (@EventOrganizerID IS NULL OR [ID] = @EventOrganizerID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
PRINT N'Creating [dbo].[spGET_EventPageSetting]'
GO
CREATE PROCEDURE [dbo].[spGET_EventPageSetting]
    @EventID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [EventID],
           [Layout],
           [ColorPrimary],
           [ColorSecondary],
           [ColorButton],
           [ColorLink],
           [LogoUrl],
           [RegistrationType],
           [RegistrationUrl],
           [PreconRegistrationType],
           [PreconRegistrationUrl],
           [SponsorPaymentType],
           [SponsorPaymentUrl],
           [SponsorshipPlan],
           [CallForSpeakersUrl],
           [CallForSpeakersEndDate],
           [SessionizeSpeakersUrl],
           [SessionizeSessionsUrl],
           [SessionizeScheduleUrl]
    FROM [dbo].[EventPageSettings]
    WHERE (@EventID IS NULL OR [EventID] = @EventID)
    ORDER BY [EventID]
    OPTION (RECOMPILE);
END;
GO
PRINT N'Creating [dbo].[spGET_EventTag]'
GO
CREATE PROCEDURE [dbo].[spGET_EventTag]
    @EventID int = NULL,
    @TagID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [EventID],
           [TagID]
    FROM [dbo].[EventTags]
    WHERE (@EventID IS NULL OR [EventID] = @EventID)
          AND (@TagID IS NULL OR [TagID] = @TagID)
    ORDER BY [EventID], [TagID]
    OPTION (RECOMPILE);
END;
GO
PRINT N'Creating [dbo].[spGET_ExternalEvent]'
GO
CREATE PROCEDURE [dbo].[spGET_ExternalEvent]
    @ExternalEventID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [BrandID],
           [Name],
           [Url],
           [LogoUrl],
           [StartDate],
           [EndDate]
    FROM [dbo].[ExternalEvents]
    WHERE (@ExternalEventID IS NULL OR [ID] = @ExternalEventID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
PRINT N'Creating [dbo].[spGET_Precon]'
GO
CREATE PROCEDURE [dbo].[spGET_Precon]
    @PreconID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [EventID],
           [Title],
           [Description],
           [PreconDate],
           [Price],
           [EarlyBirdPrice],
           [EarlyBirdEndDate],
           [RegistrationUrl],
           [SortOrder]
    FROM [dbo].[Precons]
    WHERE (@PreconID IS NULL OR [ID] = @PreconID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
PRINT N'Creating [dbo].[spGET_PreconSpeaker]'
GO
CREATE PROCEDURE [dbo].[spGET_PreconSpeaker]
    @PreconSpeakerID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [PreconID],
           [Name],
           [PhotoUrl],
           [Bio],
           [SortOrder]
    FROM [dbo].[PreconSpeakers]
    WHERE (@PreconSpeakerID IS NULL OR [ID] = @PreconSpeakerID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
PRINT N'Creating [dbo].[spGET_Registration]'
GO
CREATE PROCEDURE [dbo].[spGET_Registration]
    @RegistrationID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [EventID],
           [Email],
           [Verified],
           [Payment],
           [Currency]
    FROM [dbo].[Registration]
    WHERE (@RegistrationID IS NULL OR [ID] = @RegistrationID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
PRINT N'Creating [dbo].[spGET_Sponsor]'
GO
CREATE PROCEDURE [dbo].[spGET_Sponsor]
    @SponsorID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [SponsorLevelID],
           [Name],
           [LogoUrl],
           [WebsiteUrl],
           [SortOrder]
    FROM [dbo].[Sponsors]
    WHERE (@SponsorID IS NULL OR [ID] = @SponsorID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
PRINT N'Creating [dbo].[spGET_SponsorLevel]'
GO
CREATE PROCEDURE [dbo].[spGET_SponsorLevel]
    @SponsorLevelID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [EventID],
           [Name],
           [Price],
           [EarlyBirdPrice],
           [EarlyBirdEndDate],
           [Benefits],
           [SortOrder]
    FROM [dbo].[SponsorLevels]
    WHERE (@SponsorLevelID IS NULL OR [ID] = @SponsorLevelID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
PRINT N'Creating [dbo].[spGET_Status]'
GO
CREATE PROCEDURE [dbo].[spGET_Status]
    @StatusID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [Description],
           [Active]
    FROM [dbo].[Status]
    WHERE (@StatusID IS NULL OR [ID] = @StatusID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
PRINT N'Creating [dbo].[spGET_Tag]'
GO
CREATE PROCEDURE [dbo].[spGET_Tag]
    @TagID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [Name]
    FROM [dbo].[Tags]
    WHERE (@TagID IS NULL OR [ID] = @TagID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
PRINT N'Creating [dbo].[spGET_User]'
GO
CREATE PROCEDURE [dbo].[spGET_User]
    @UserID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [NAME],
           [email]
    FROM [dbo].[Users]
    WHERE (@UserID IS NULL OR [ID] = @UserID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
PRINT N'Creating [dbo].[spGET_Venue]'
GO
CREATE PROCEDURE [dbo].[spGET_Venue]
    @VenueID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [Name],
           [AddressLine1],
           [AddressLine2],
           [City],
           [Region],
           [PostalCode],
           [Country],
           [MapUrl],
           [MapEmbedUrl],
           [ParkingNotes],
           [HotelNotes]
    FROM [dbo].[Venues]
    WHERE (@VenueID IS NULL OR [ID] = @VenueID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
PRINT N'Creating [dbo].[spINS_Brand]'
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
PRINT N'Creating [dbo].[spINS_Event]'
GO
CREATE PROCEDURE [dbo].[spINS_Event]
    @BrandID int,
    @EventNumber int = NULL,
    @Slug varchar(100),
    @Title nvarchar(200),
    @Description nvarchar(max) = NULL,
    @StartDate datetime2(0),
    @EndDate datetime2(0),
    @TimeZoneId varchar(50),
    @IsVirtual bit = 0,
    @VenueID int = NULL,
    @Capacity smallint = NULL,
    @LunchPrice decimal(10,2) = NULL,
    @Currency char(3) = 'USD',
    @Deadline datetime2(0) = NULL,
    @Status int
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Events]
    (
        [BrandID],
        [EventNumber],
        [Slug],
        [Title],
        [Description],
        [StartDate],
        [EndDate],
        [TimeZoneId],
        [IsVirtual],
        [VenueID],
        [Capacity],
        [LunchPrice],
        [Currency],
        [Deadline],
        [Status]
    )
    VALUES
    (
        @BrandID,
        @EventNumber,
        @Slug,
        @Title,
        @Description,
        @StartDate,
        @EndDate,
        @TimeZoneId,
        @IsVirtual,
        @VenueID,
        @Capacity,
        @LunchPrice,
        @Currency,
        @Deadline,
        @Status
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [EventID];
END;
GO
PRINT N'Creating [dbo].[spINS_EventLink]'
GO
CREATE PROCEDURE [dbo].[spINS_EventLink]
    @EventID int,
    @LinkType varchar(20),
    @Url nvarchar(500),
    @SortOrder smallint = 0
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[EventLinks]
    (
        [EventID],
        [LinkType],
        [Url],
        [SortOrder]
    )
    VALUES
    (
        @EventID,
        @LinkType,
        @Url,
        @SortOrder
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [EventLinkID];
END;
GO
PRINT N'Creating [dbo].[spINS_EventOrganizer]'
GO
CREATE PROCEDURE [dbo].[spINS_EventOrganizer]
    @EventID int,
    @Name nvarchar(200),
    @Email nvarchar(300) = NULL,
    @XHandle varchar(50) = NULL,
    @LinkedInUrl nvarchar(500) = NULL,
    @WebsiteUrl nvarchar(500) = NULL,
    @SortOrder smallint = 0
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[EventOrganizers]
    (
        [EventID],
        [Name],
        [Email],
        [XHandle],
        [LinkedInUrl],
        [WebsiteUrl],
        [SortOrder]
    )
    VALUES
    (
        @EventID,
        @Name,
        @Email,
        @XHandle,
        @LinkedInUrl,
        @WebsiteUrl,
        @SortOrder
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [EventOrganizerID];
END;
GO
PRINT N'Creating [dbo].[spINS_EventPageSetting]'
GO
CREATE PROCEDURE [dbo].[spINS_EventPageSetting]
    @EventID int,
    @Layout varchar(10) = 'poster',
    @ColorPrimary char(7) = NULL,
    @ColorSecondary char(7) = NULL,
    @ColorButton char(7) = NULL,
    @ColorLink char(7) = NULL,
    @LogoUrl nvarchar(500) = NULL,
    @RegistrationType varchar(10) = NULL,
    @RegistrationUrl nvarchar(500) = NULL,
    @PreconRegistrationType varchar(10) = NULL,
    @PreconRegistrationUrl nvarchar(500) = NULL,
    @SponsorPaymentType varchar(10) = NULL,
    @SponsorPaymentUrl nvarchar(500) = NULL,
    @SponsorshipPlan nvarchar(max) = NULL,
    @CallForSpeakersUrl nvarchar(500) = NULL,
    @CallForSpeakersEndDate date = NULL,
    @SessionizeSpeakersUrl nvarchar(500) = NULL,
    @SessionizeSessionsUrl nvarchar(500) = NULL,
    @SessionizeScheduleUrl nvarchar(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[EventPageSettings]
    (
        [EventID],
        [Layout],
        [ColorPrimary],
        [ColorSecondary],
        [ColorButton],
        [ColorLink],
        [LogoUrl],
        [RegistrationType],
        [RegistrationUrl],
        [PreconRegistrationType],
        [PreconRegistrationUrl],
        [SponsorPaymentType],
        [SponsorPaymentUrl],
        [SponsorshipPlan],
        [CallForSpeakersUrl],
        [CallForSpeakersEndDate],
        [SessionizeSpeakersUrl],
        [SessionizeSessionsUrl],
        [SessionizeScheduleUrl]
    )
    VALUES
    (
        @EventID,
        @Layout,
        @ColorPrimary,
        @ColorSecondary,
        @ColorButton,
        @ColorLink,
        @LogoUrl,
        @RegistrationType,
        @RegistrationUrl,
        @PreconRegistrationType,
        @PreconRegistrationUrl,
        @SponsorPaymentType,
        @SponsorPaymentUrl,
        @SponsorshipPlan,
        @CallForSpeakersUrl,
        @CallForSpeakersEndDate,
        @SessionizeSpeakersUrl,
        @SessionizeSessionsUrl,
        @SessionizeScheduleUrl
    );
END;
GO
PRINT N'Creating [dbo].[spINS_EventTag]'
GO
CREATE PROCEDURE [dbo].[spINS_EventTag]
    @EventID int,
    @TagID int
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[EventTags]
    (
        [EventID],
        [TagID]
    )
    VALUES
    (
        @EventID,
        @TagID
    );
END;
GO
PRINT N'Creating [dbo].[spINS_ExternalEvent]'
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
PRINT N'Creating [dbo].[spINS_Precon]'
GO
CREATE PROCEDURE [dbo].[spINS_Precon]
    @EventID int,
    @Title nvarchar(200),
    @Description nvarchar(max) = NULL,
    @PreconDate date = NULL,
    @Price decimal(10,2) = NULL,
    @EarlyBirdPrice decimal(10,2) = NULL,
    @EarlyBirdEndDate date = NULL,
    @RegistrationUrl nvarchar(500) = NULL,
    @SortOrder smallint = 0
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Precons]
    (
        [EventID],
        [Title],
        [Description],
        [PreconDate],
        [Price],
        [EarlyBirdPrice],
        [EarlyBirdEndDate],
        [RegistrationUrl],
        [SortOrder]
    )
    VALUES
    (
        @EventID,
        @Title,
        @Description,
        @PreconDate,
        @Price,
        @EarlyBirdPrice,
        @EarlyBirdEndDate,
        @RegistrationUrl,
        @SortOrder
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [PreconID];
END;
GO
PRINT N'Creating [dbo].[spINS_PreconSpeaker]'
GO
CREATE PROCEDURE [dbo].[spINS_PreconSpeaker]
    @PreconID int,
    @Name nvarchar(200),
    @PhotoUrl nvarchar(500) = NULL,
    @Bio nvarchar(max) = NULL,
    @SortOrder smallint = 0
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[PreconSpeakers]
    (
        [PreconID],
        [Name],
        [PhotoUrl],
        [Bio],
        [SortOrder]
    )
    VALUES
    (
        @PreconID,
        @Name,
        @PhotoUrl,
        @Bio,
        @SortOrder
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [PreconSpeakerID];
END;
GO
PRINT N'Creating [dbo].[spINS_Registration]'
GO
CREATE PROCEDURE [dbo].[spINS_Registration]
    @RegistrationID int,
    @EventID int,
    @Email varchar(50),
    @Verified bit,
    @Payment numeric(4,4),
    @Currency int
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Registration]
    (
        [ID],
        [EventID],
        [Email],
        [Verified],
        [Payment],
        [Currency]
    )
    VALUES
    (
        @RegistrationID,
        @EventID,
        @Email,
        @Verified,
        @Payment,
        @Currency
    );
END;
GO
PRINT N'Creating [dbo].[spINS_Sponsor]'
GO
CREATE PROCEDURE [dbo].[spINS_Sponsor]
    @SponsorLevelID int,
    @Name nvarchar(200),
    @LogoUrl nvarchar(500) = NULL,
    @WebsiteUrl nvarchar(500) = NULL,
    @SortOrder smallint = 0
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Sponsors]
    (
        [SponsorLevelID],
        [Name],
        [LogoUrl],
        [WebsiteUrl],
        [SortOrder]
    )
    VALUES
    (
        @SponsorLevelID,
        @Name,
        @LogoUrl,
        @WebsiteUrl,
        @SortOrder
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [SponsorID];
END;
GO
PRINT N'Creating [dbo].[spINS_SponsorLevel]'
GO
CREATE PROCEDURE [dbo].[spINS_SponsorLevel]
    @EventID int,
    @Name nvarchar(100),
    @Price decimal(10,2) = NULL,
    @EarlyBirdPrice decimal(10,2) = NULL,
    @EarlyBirdEndDate date = NULL,
    @Benefits nvarchar(max) = NULL,
    @SortOrder smallint = 0
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[SponsorLevels]
    (
        [EventID],
        [Name],
        [Price],
        [EarlyBirdPrice],
        [EarlyBirdEndDate],
        [Benefits],
        [SortOrder]
    )
    VALUES
    (
        @EventID,
        @Name,
        @Price,
        @EarlyBirdPrice,
        @EarlyBirdEndDate,
        @Benefits,
        @SortOrder
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [SponsorLevelID];
END;
GO
PRINT N'Creating [dbo].[spINS_Status]'
GO
CREATE PROCEDURE [dbo].[spINS_Status]
    @StatusID int,
    @Description varchar(50),
    @Active bit
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Status]
    (
        [ID],
        [Description],
        [Active]
    )
    VALUES
    (
        @StatusID,
        @Description,
        @Active
    );
END;
GO
PRINT N'Creating [dbo].[spINS_Tag]'
GO
CREATE PROCEDURE [dbo].[spINS_Tag]
    @Name nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Tags]
    (
        [Name]
    )
    VALUES
    (
        @Name
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [TagID];
END;
GO
PRINT N'Creating [dbo].[spINS_User]'
GO
CREATE PROCEDURE [dbo].[spINS_User]
    @UserID int,
    @NAME varchar(100),
    @email varchar(300)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Users]
    (
        [ID],
        [NAME],
        [email]
    )
    VALUES
    (
        @UserID,
        @NAME,
        @email
    );
END;
GO
PRINT N'Creating [dbo].[spINS_Venue]'
GO
CREATE PROCEDURE [dbo].[spINS_Venue]
    @Name nvarchar(200),
    @AddressLine1 nvarchar(200) = NULL,
    @AddressLine2 nvarchar(200) = NULL,
    @City nvarchar(100) = NULL,
    @Region nvarchar(100) = NULL,
    @PostalCode nvarchar(20) = NULL,
    @Country nvarchar(100) = NULL,
    @MapUrl nvarchar(500) = NULL,
    @MapEmbedUrl nvarchar(500) = NULL,
    @ParkingNotes nvarchar(max) = NULL,
    @HotelNotes nvarchar(max) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Venues]
    (
        [Name],
        [AddressLine1],
        [AddressLine2],
        [City],
        [Region],
        [PostalCode],
        [Country],
        [MapUrl],
        [MapEmbedUrl],
        [ParkingNotes],
        [HotelNotes]
    )
    VALUES
    (
        @Name,
        @AddressLine1,
        @AddressLine2,
        @City,
        @Region,
        @PostalCode,
        @Country,
        @MapUrl,
        @MapEmbedUrl,
        @ParkingNotes,
        @HotelNotes
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [VenueID];
END;
GO
PRINT N'Creating [dbo].[spUPD_Brand]'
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
PRINT N'Creating [dbo].[spUPD_Event]'
GO
CREATE PROCEDURE [dbo].[spUPD_Event]
    @EventID int,
    @BrandID int,
    @EventNumber int,
    @Slug varchar(100),
    @Title nvarchar(200),
    @Description nvarchar(max),
    @StartDate datetime2(0),
    @EndDate datetime2(0),
    @TimeZoneId varchar(50),
    @IsVirtual bit,
    @VenueID int,
    @Capacity smallint,
    @LunchPrice decimal(10,2),
    @Currency char(3),
    @Deadline datetime2(0),
    @Status int
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Events]
    SET [BrandID] = @BrandID,
        [EventNumber] = @EventNumber,
        [Slug] = @Slug,
        [Title] = @Title,
        [Description] = @Description,
        [StartDate] = @StartDate,
        [EndDate] = @EndDate,
        [TimeZoneId] = @TimeZoneId,
        [IsVirtual] = @IsVirtual,
        [VenueID] = @VenueID,
        [Capacity] = @Capacity,
        [LunchPrice] = @LunchPrice,
        [Currency] = @Currency,
        [Deadline] = @Deadline,
        [Status] = @Status
    WHERE [ID] = @EventID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spUPD_EventLink]'
GO
CREATE PROCEDURE [dbo].[spUPD_EventLink]
    @EventLinkID int,
    @EventID int,
    @LinkType varchar(20),
    @Url nvarchar(500),
    @SortOrder smallint
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[EventLinks]
    SET [EventID] = @EventID,
        [LinkType] = @LinkType,
        [Url] = @Url,
        [SortOrder] = @SortOrder
    WHERE [ID] = @EventLinkID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spUPD_EventOrganizer]'
GO
CREATE PROCEDURE [dbo].[spUPD_EventOrganizer]
    @EventOrganizerID int,
    @EventID int,
    @Name nvarchar(200),
    @Email nvarchar(300),
    @XHandle varchar(50),
    @LinkedInUrl nvarchar(500),
    @WebsiteUrl nvarchar(500),
    @SortOrder smallint
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[EventOrganizers]
    SET [EventID] = @EventID,
        [Name] = @Name,
        [Email] = @Email,
        [XHandle] = @XHandle,
        [LinkedInUrl] = @LinkedInUrl,
        [WebsiteUrl] = @WebsiteUrl,
        [SortOrder] = @SortOrder
    WHERE [ID] = @EventOrganizerID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spUPD_EventPageSetting]'
GO
CREATE PROCEDURE [dbo].[spUPD_EventPageSetting]
    @EventID int,
    @Layout varchar(10),
    @ColorPrimary char(7),
    @ColorSecondary char(7),
    @ColorButton char(7),
    @ColorLink char(7),
    @LogoUrl nvarchar(500),
    @RegistrationType varchar(10),
    @RegistrationUrl nvarchar(500),
    @PreconRegistrationType varchar(10),
    @PreconRegistrationUrl nvarchar(500),
    @SponsorPaymentType varchar(10),
    @SponsorPaymentUrl nvarchar(500),
    @SponsorshipPlan nvarchar(max),
    @CallForSpeakersUrl nvarchar(500),
    @CallForSpeakersEndDate date,
    @SessionizeSpeakersUrl nvarchar(500),
    @SessionizeSessionsUrl nvarchar(500),
    @SessionizeScheduleUrl nvarchar(500)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[EventPageSettings]
    SET [Layout] = @Layout,
        [ColorPrimary] = @ColorPrimary,
        [ColorSecondary] = @ColorSecondary,
        [ColorButton] = @ColorButton,
        [ColorLink] = @ColorLink,
        [LogoUrl] = @LogoUrl,
        [RegistrationType] = @RegistrationType,
        [RegistrationUrl] = @RegistrationUrl,
        [PreconRegistrationType] = @PreconRegistrationType,
        [PreconRegistrationUrl] = @PreconRegistrationUrl,
        [SponsorPaymentType] = @SponsorPaymentType,
        [SponsorPaymentUrl] = @SponsorPaymentUrl,
        [SponsorshipPlan] = @SponsorshipPlan,
        [CallForSpeakersUrl] = @CallForSpeakersUrl,
        [CallForSpeakersEndDate] = @CallForSpeakersEndDate,
        [SessionizeSpeakersUrl] = @SessionizeSpeakersUrl,
        [SessionizeSessionsUrl] = @SessionizeSessionsUrl,
        [SessionizeScheduleUrl] = @SessionizeScheduleUrl
    WHERE [EventID] = @EventID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spUPD_EventTag]'
GO
CREATE PROCEDURE [dbo].[spUPD_EventTag]
    @EventID int,
    @TagID int,
    @NewTagID int
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[EventTags]
    SET [TagID] = @NewTagID
    WHERE [EventID] = @EventID AND [TagID] = @TagID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spUPD_ExternalEvent]'
GO
CREATE PROCEDURE [dbo].[spUPD_ExternalEvent]
    @ExternalEventID int,
    @BrandID int,
    @Name nvarchar(200),
    @Url nvarchar(500),
    @LogoUrl nvarchar(500),
    @StartDate date,
    @EndDate date
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[ExternalEvents]
    SET [BrandID] = @BrandID,
        [Name] = @Name,
        [Url] = @Url,
        [LogoUrl] = @LogoUrl,
        [StartDate] = @StartDate,
        [EndDate] = @EndDate
    WHERE [ID] = @ExternalEventID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spUPD_Precon]'
GO
CREATE PROCEDURE [dbo].[spUPD_Precon]
    @PreconID int,
    @EventID int,
    @Title nvarchar(200),
    @Description nvarchar(max),
    @PreconDate date,
    @Price decimal(10,2),
    @EarlyBirdPrice decimal(10,2),
    @EarlyBirdEndDate date,
    @RegistrationUrl nvarchar(500),
    @SortOrder smallint
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Precons]
    SET [EventID] = @EventID,
        [Title] = @Title,
        [Description] = @Description,
        [PreconDate] = @PreconDate,
        [Price] = @Price,
        [EarlyBirdPrice] = @EarlyBirdPrice,
        [EarlyBirdEndDate] = @EarlyBirdEndDate,
        [RegistrationUrl] = @RegistrationUrl,
        [SortOrder] = @SortOrder
    WHERE [ID] = @PreconID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spUPD_PreconSpeaker]'
GO
CREATE PROCEDURE [dbo].[spUPD_PreconSpeaker]
    @PreconSpeakerID int,
    @PreconID int,
    @Name nvarchar(200),
    @PhotoUrl nvarchar(500),
    @Bio nvarchar(max),
    @SortOrder smallint
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[PreconSpeakers]
    SET [PreconID] = @PreconID,
        [Name] = @Name,
        [PhotoUrl] = @PhotoUrl,
        [Bio] = @Bio,
        [SortOrder] = @SortOrder
    WHERE [ID] = @PreconSpeakerID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spUPD_Registration]'
GO
CREATE PROCEDURE [dbo].[spUPD_Registration]
    @RegistrationID int,
    @EventID int,
    @Email varchar(50),
    @Verified bit,
    @Payment numeric(4,4),
    @Currency int
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Registration]
    SET [EventID] = @EventID,
        [Email] = @Email,
        [Verified] = @Verified,
        [Payment] = @Payment,
        [Currency] = @Currency
    WHERE [ID] = @RegistrationID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spUPD_Sponsor]'
GO
CREATE PROCEDURE [dbo].[spUPD_Sponsor]
    @SponsorID int,
    @SponsorLevelID int,
    @Name nvarchar(200),
    @LogoUrl nvarchar(500),
    @WebsiteUrl nvarchar(500),
    @SortOrder smallint
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Sponsors]
    SET [SponsorLevelID] = @SponsorLevelID,
        [Name] = @Name,
        [LogoUrl] = @LogoUrl,
        [WebsiteUrl] = @WebsiteUrl,
        [SortOrder] = @SortOrder
    WHERE [ID] = @SponsorID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spUPD_SponsorLevel]'
GO
CREATE PROCEDURE [dbo].[spUPD_SponsorLevel]
    @SponsorLevelID int,
    @EventID int,
    @Name nvarchar(100),
    @Price decimal(10,2),
    @EarlyBirdPrice decimal(10,2),
    @EarlyBirdEndDate date,
    @Benefits nvarchar(max),
    @SortOrder smallint
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[SponsorLevels]
    SET [EventID] = @EventID,
        [Name] = @Name,
        [Price] = @Price,
        [EarlyBirdPrice] = @EarlyBirdPrice,
        [EarlyBirdEndDate] = @EarlyBirdEndDate,
        [Benefits] = @Benefits,
        [SortOrder] = @SortOrder
    WHERE [ID] = @SponsorLevelID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spUPD_Status]'
GO
CREATE PROCEDURE [dbo].[spUPD_Status]
    @StatusID int,
    @Description varchar(50),
    @Active bit
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Status]
    SET [Description] = @Description,
        [Active] = @Active
    WHERE [ID] = @StatusID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spUPD_Tag]'
GO
CREATE PROCEDURE [dbo].[spUPD_Tag]
    @TagID int,
    @Name nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Tags]
    SET [Name] = @Name
    WHERE [ID] = @TagID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spUPD_User]'
GO
CREATE PROCEDURE [dbo].[spUPD_User]
    @UserID int,
    @NAME varchar(100),
    @email varchar(300)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Users]
    SET [NAME] = @NAME,
        [email] = @email
    WHERE [ID] = @UserID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spUPD_Venue]'
GO
CREATE PROCEDURE [dbo].[spUPD_Venue]
    @VenueID int,
    @Name nvarchar(200),
    @AddressLine1 nvarchar(200),
    @AddressLine2 nvarchar(200),
    @City nvarchar(100),
    @Region nvarchar(100),
    @PostalCode nvarchar(20),
    @Country nvarchar(100),
    @MapUrl nvarchar(500),
    @MapEmbedUrl nvarchar(500),
    @ParkingNotes nvarchar(max),
    @HotelNotes nvarchar(max)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Venues]
    SET [Name] = @Name,
        [AddressLine1] = @AddressLine1,
        [AddressLine2] = @AddressLine2,
        [City] = @City,
        [Region] = @Region,
        [PostalCode] = @PostalCode,
        [Country] = @Country,
        [MapUrl] = @MapUrl,
        [MapEmbedUrl] = @MapEmbedUrl,
        [ParkingNotes] = @ParkingNotes,
        [HotelNotes] = @HotelNotes
    WHERE [ID] = @VenueID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [web].[GetBrandByHostName]'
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
PRINT N'Creating [web].[GetEventBySlug]'
GO
CREATE PROCEDURE [web].[GetEventBySlug]
    @BrandID int,
    @Slug varchar(100)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @EventID int;

    -- Draft and reserved events have no public page.
    SELECT @EventID = e.ID
    FROM dbo.Events AS e
    INNER JOIN dbo.Status AS s ON s.ID = e.Status
    WHERE e.BrandID = @BrandID
          AND e.Slug = @Slug
          AND s.Description IN ('Published', 'Cancelled');

    -- 1. Event, page settings and venue. Colors fall back to the brand.
    SELECT e.ID, e.EventNumber, e.Slug, e.Title, e.Description, e.StartDate, e.EndDate, e.TimeZoneId,
           e.IsVirtual, e.Capacity, e.LunchPrice, e.Currency, e.Deadline, s.Description AS StatusName,
           COALESCE(p.Layout, 'poster') AS Layout,
           COALESCE(p.ColorPrimary, b.ColorPrimary) AS ColorPrimary,
           COALESCE(p.ColorSecondary, b.ColorSecondary) AS ColorSecondary,
           COALESCE(p.ColorButton, b.ColorButton) AS ColorButton,
           COALESCE(p.ColorLink, b.ColorLink) AS ColorLink,
           COALESCE(p.LogoUrl, b.LogoUrl) AS LogoUrl,
           p.RegistrationType, p.RegistrationUrl, p.PreconRegistrationType, p.PreconRegistrationUrl,
           p.SponsorPaymentType, p.SponsorPaymentUrl, p.SponsorshipPlan,
           p.CallForSpeakersUrl, p.CallForSpeakersEndDate,
           p.SessionizeSpeakersUrl, p.SessionizeSessionsUrl, p.SessionizeScheduleUrl,
           v.Name AS VenueName, v.AddressLine1, v.AddressLine2, v.City, v.Region, v.PostalCode, v.Country,
           v.MapUrl, v.MapEmbedUrl, v.ParkingNotes, v.HotelNotes
    FROM dbo.Events AS e
    INNER JOIN dbo.Brands AS b ON b.ID = e.BrandID
    INNER JOIN dbo.Status AS s ON s.ID = e.Status
    LEFT JOIN dbo.EventPageSettings AS p ON p.EventID = e.ID
    LEFT JOIN dbo.Venues AS v ON v.ID = e.VenueID
    WHERE e.ID = @EventID;

    -- 2. Links
    SELECT l.LinkType, l.Url
    FROM dbo.EventLinks AS l
    WHERE l.EventID = @EventID
    ORDER BY l.SortOrder, l.ID;

    -- 3. Organizers
    SELECT o.Name, o.Email, o.XHandle, o.LinkedInUrl, o.WebsiteUrl
    FROM dbo.EventOrganizers AS o
    WHERE o.EventID = @EventID
    ORDER BY o.SortOrder, o.ID;

    -- 4. Pre-cons
    SELECT pc.ID, pc.Title, pc.Description, pc.PreconDate, pc.Price, pc.EarlyBirdPrice,
           pc.EarlyBirdEndDate, pc.RegistrationUrl
    FROM dbo.Precons AS pc
    WHERE pc.EventID = @EventID
    ORDER BY pc.SortOrder, pc.ID;

    -- 5. Pre-con speakers
    SELECT ps.PreconID, ps.Name, ps.PhotoUrl, ps.Bio
    FROM dbo.PreconSpeakers AS ps
    INNER JOIN dbo.Precons AS pc ON pc.ID = ps.PreconID
    WHERE pc.EventID = @EventID
    ORDER BY pc.SortOrder, pc.ID, ps.SortOrder, ps.ID;

    -- 6. Sponsor levels
    SELECT sl.ID, sl.Name, sl.Price, sl.EarlyBirdPrice, sl.EarlyBirdEndDate, sl.Benefits
    FROM dbo.SponsorLevels AS sl
    WHERE sl.EventID = @EventID
    ORDER BY sl.SortOrder, sl.ID;

    -- 7. Sponsors
    SELECT sp.SponsorLevelID, sp.Name, sp.LogoUrl, sp.WebsiteUrl
    FROM dbo.Sponsors AS sp
    INNER JOIN dbo.SponsorLevels AS sl ON sl.ID = sp.SponsorLevelID
    WHERE sl.EventID = @EventID
    ORDER BY sl.SortOrder, sl.ID, sp.SortOrder, sp.ID;

    -- 8. Tags
    SELECT t.Name
    FROM dbo.EventTags AS et
    INNER JOIN dbo.Tags AS t ON t.ID = et.TagID
    WHERE et.EventID = @EventID
    ORDER BY t.Name;
END;
GO
PRINT N'Creating [web].[GetExternalEvents]'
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
PRINT N'Creating [web].[GetPastEvents]'
GO
CREATE PROCEDURE [web].[GetPastEvents]
    @BrandID int,
    @AsOfDate date,
    @Page int = 1,
    @PageSize int = 50
AS
BEGIN
    SET NOCOUNT ON;

    SET @Page = CASE WHEN @Page >= 1 THEN @Page ELSE 1 END;
    SET @PageSize = CASE WHEN @PageSize BETWEEN 1 AND 200 THEN @PageSize ELSE 50 END;

    SELECT e.ID, e.EventNumber, e.Slug, e.Title, e.StartDate, e.EndDate, e.TimeZoneId, e.IsVirtual,
           v.City, v.Region, v.Country,
           COUNT(*) OVER () AS TotalEvents
    FROM dbo.Events AS e
    INNER JOIN dbo.Status AS s ON s.ID = e.Status
    LEFT JOIN dbo.Venues AS v ON v.ID = e.VenueID
    WHERE e.BrandID = @BrandID
          AND s.Description = 'Published'
          AND e.EndDate < @AsOfDate
    ORDER BY e.StartDate DESC, e.ID DESC
    OFFSET (CAST(@Page AS bigint) - 1) * @PageSize ROWS FETCH NEXT @PageSize ROWS ONLY;
END;
GO
PRINT N'Creating [web].[GetReservedEvents]'
GO
CREATE PROCEDURE [web].[GetReservedEvents]
    @BrandID int,
    @AsOfDate date
AS
BEGIN
    SET NOCOUNT ON;

    SELECT e.ID, e.EventNumber, e.Slug, e.Title, e.StartDate, e.EndDate, e.TimeZoneId, e.IsVirtual,
           v.City, v.Region, v.Country
    FROM dbo.Events AS e
    INNER JOIN dbo.Status AS s ON s.ID = e.Status
    LEFT JOIN dbo.Venues AS v ON v.ID = e.VenueID
    WHERE e.BrandID = @BrandID
          AND s.Description = 'Reserved'
          AND e.EndDate >= @AsOfDate
    ORDER BY e.StartDate, e.ID;
END;
GO
PRINT N'Creating [web].[GetUpcomingEvents]'
GO
CREATE PROCEDURE [web].[GetUpcomingEvents]
    @BrandID int,
    @AsOfDate date
AS
BEGIN
    SET NOCOUNT ON;

    SELECT e.ID, e.EventNumber, e.Slug, e.Title, e.StartDate, e.EndDate, e.TimeZoneId, e.IsVirtual,
           v.City, v.Region, v.Country
    FROM dbo.Events AS e
    INNER JOIN dbo.Status AS s ON s.ID = e.Status
    LEFT JOIN dbo.Venues AS v ON v.ID = e.VenueID
    WHERE e.BrandID = @BrandID
          AND s.Description = 'Published'
          AND e.EndDate >= @AsOfDate
    ORDER BY e.StartDate, e.ID;
END;
GO
PRINT N'Adding constraints to [dbo].[EventPageSettings]'
GO
ALTER TABLE [dbo].[EventPageSettings] ADD CONSTRAINT [CK_EventPageSettings_Layout] CHECK (([Layout]='tabs' OR [Layout]='rail' OR [Layout]='poster'))
GO
ALTER TABLE [dbo].[EventPageSettings] ADD CONSTRAINT [CK_EventPageSettings_RegistrationType] CHECK (([RegistrationType]='internal' OR [RegistrationType]='zeffy' OR [RegistrationType]='eventbrite' OR [RegistrationType]='link'))
GO
ALTER TABLE [dbo].[EventPageSettings] ADD CONSTRAINT [CK_EventPageSettings_PreconRegistrationType] CHECK (([PreconRegistrationType]='zeffy' OR [PreconRegistrationType]='eventbrite' OR [PreconRegistrationType]='link'))
GO
ALTER TABLE [dbo].[EventPageSettings] ADD CONSTRAINT [CK_EventPageSettings_SponsorPaymentType] CHECK (([SponsorPaymentType]='zeffy' OR [SponsorPaymentType]='link'))
GO
PRINT N'Adding constraints to [dbo].[Events]'
GO
ALTER TABLE [dbo].[Events] ADD CONSTRAINT [CK_Events_Capacity] CHECK (([Capacity]>(0)))
GO
ALTER TABLE [dbo].[Events] ADD CONSTRAINT [CK_Events_Dates] CHECK (([EndDate]>=[StartDate]))
GO
PRINT N'Adding constraints to [dbo].[ExternalEvents]'
GO
ALTER TABLE [dbo].[ExternalEvents] ADD CONSTRAINT [CK_ExternalEvents_Dates] CHECK (([EndDate]>=[StartDate]))
GO
PRINT N'Adding foreign keys to [dbo].[Events]'
GO
ALTER TABLE [dbo].[Events] ADD CONSTRAINT [FK_Events_Brands] FOREIGN KEY ([BrandID]) REFERENCES [dbo].[Brands] ([ID])
GO
ALTER TABLE [dbo].[Events] ADD CONSTRAINT [FK_Events_Venues] FOREIGN KEY ([VenueID]) REFERENCES [dbo].[Venues] ([ID])
GO
ALTER TABLE [dbo].[Events] ADD CONSTRAINT [FK_Events_Status] FOREIGN KEY ([Status]) REFERENCES [dbo].[Status] ([ID])
GO
PRINT N'Adding foreign keys to [dbo].[ExternalEvents]'
GO
ALTER TABLE [dbo].[ExternalEvents] ADD CONSTRAINT [FK_ExternalEvents_Brands] FOREIGN KEY ([BrandID]) REFERENCES [dbo].[Brands] ([ID])
GO
PRINT N'Adding foreign keys to [dbo].[EventLinks]'
GO
ALTER TABLE [dbo].[EventLinks] ADD CONSTRAINT [FK_EventLinks_Events] FOREIGN KEY ([EventID]) REFERENCES [dbo].[Events] ([ID])
GO
PRINT N'Adding foreign keys to [dbo].[EventOrganizers]'
GO
ALTER TABLE [dbo].[EventOrganizers] ADD CONSTRAINT [FK_EventOrganizers_Events] FOREIGN KEY ([EventID]) REFERENCES [dbo].[Events] ([ID])
GO
PRINT N'Adding foreign keys to [dbo].[EventPageSettings]'
GO
ALTER TABLE [dbo].[EventPageSettings] ADD CONSTRAINT [FK_EventPageSettings_Events] FOREIGN KEY ([EventID]) REFERENCES [dbo].[Events] ([ID])
GO
PRINT N'Adding foreign keys to [dbo].[EventTags]'
GO
ALTER TABLE [dbo].[EventTags] ADD CONSTRAINT [FK_EventTags_Events] FOREIGN KEY ([EventID]) REFERENCES [dbo].[Events] ([ID])
GO
ALTER TABLE [dbo].[EventTags] ADD CONSTRAINT [FK_EventTags_Tags] FOREIGN KEY ([TagID]) REFERENCES [dbo].[Tags] ([ID])
GO
PRINT N'Adding foreign keys to [dbo].[Precons]'
GO
ALTER TABLE [dbo].[Precons] ADD CONSTRAINT [FK_Precons_Events] FOREIGN KEY ([EventID]) REFERENCES [dbo].[Events] ([ID])
GO
PRINT N'Adding foreign keys to [dbo].[SponsorLevels]'
GO
ALTER TABLE [dbo].[SponsorLevels] ADD CONSTRAINT [FK_SponsorLevels_Events] FOREIGN KEY ([EventID]) REFERENCES [dbo].[Events] ([ID])
GO
PRINT N'Adding foreign keys to [dbo].[PreconSpeakers]'
GO
ALTER TABLE [dbo].[PreconSpeakers] ADD CONSTRAINT [FK_PreconSpeakers_Precons] FOREIGN KEY ([PreconID]) REFERENCES [dbo].[Precons] ([ID])
GO
PRINT N'Adding foreign keys to [dbo].[Sponsors]'
GO
ALTER TABLE [dbo].[Sponsors] ADD CONSTRAINT [FK_Sponsors_SponsorLevels] FOREIGN KEY ([SponsorLevelID]) REFERENCES [dbo].[SponsorLevels] ([ID])
GO
PRINT N'Altering permissions on SCHEMA:: [web]'
GO
GRANT EXECUTE ON SCHEMA:: [web] TO [web_app]
GO

SET NUMERIC_ROUNDABORT OFF
GO
SET ANSI_PADDING, ANSI_WARNINGS, CONCAT_NULL_YIELDS_NULL, ARITHABORT, QUOTED_IDENTIFIER, ANSI_NULLS, NOCOUNT ON
GO
SET DATEFORMAT YMD
GO
SET XACT_ABORT ON
GO

PRINT(N'Add 2 rows to [dbo].[Brands]')
SET IDENTITY_INSERT [dbo].[Brands] ON
INSERT INTO [dbo].[Brands] ([ID], [Name], [Slug], [HostName], [LogoUrl], [ColorPrimary], [ColorSecondary], [ColorButton], [ColorLink], [ContactEmail], [PrivacyUrl], [CodeOfConductUrl], [IsActive]) VALUES (1, N'Day of Data', 'day-of-data', 'dayofdata.org', N'https://dayofdata.org/assets/img/logos/Just_icon_Color.png', '#12303B', '#ED4D31', '#F2B544', '#2B5F8C', N'admin@sqlsaturday.com', N'https://dayofdata.org/data', N'https://dayofdata.org/coc', 1)
INSERT INTO [dbo].[Brands] ([ID], [Name], [Slug], [HostName], [LogoUrl], [ColorPrimary], [ColorSecondary], [ColorButton], [ColorLink], [ContactEmail], [PrivacyUrl], [CodeOfConductUrl], [IsActive]) VALUES (2, N'SQL Saturday', 'sql-saturday', 'sqlsaturday.com', N'https://sqlsaturday.com/assets/img/logos/Just_icon_Color.png', '#12303B', '#ED4D31', '#F2B544', '#2B5F8C', N'admin@sqlsaturday.com', N'https://sqlsaturday.com/data', N'https://sqlsaturday.com/coc', 1)
SET IDENTITY_INSERT [dbo].[Brands] OFF

PRINT(N'Add 4 rows to [dbo].[Status]')
INSERT INTO [dbo].[Status] ([ID], [Description], [Active]) VALUES (1, 'Draft', 1)
INSERT INTO [dbo].[Status] ([ID], [Description], [Active]) VALUES (2, 'Reserved', 1)
INSERT INTO [dbo].[Status] ([ID], [Description], [Active]) VALUES (3, 'Published', 1)
INSERT INTO [dbo].[Status] ([ID], [Description], [Active]) VALUES (4, 'Cancelled', 1)

