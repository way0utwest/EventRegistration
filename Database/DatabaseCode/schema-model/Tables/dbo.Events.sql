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
ALTER TABLE [dbo].[Events] ADD CONSTRAINT [CK_Events_Capacity] CHECK (([Capacity]>(0)))
GO
ALTER TABLE [dbo].[Events] ADD CONSTRAINT [CK_Events_Dates] CHECK (([EndDate]>=[StartDate]))
GO
ALTER TABLE [dbo].[Events] ADD CONSTRAINT [PK_Events] PRIMARY KEY CLUSTERED ([ID])
GO
ALTER TABLE [dbo].[Events] ADD CONSTRAINT [UQ_Events_Brand_Slug] UNIQUE NONCLUSTERED ([BrandID], [Slug])
GO
CREATE NONCLUSTERED INDEX [IX_Events_Brand_Status_StartDate] ON [dbo].[Events] ([BrandID], [Status], [StartDate]) INCLUDE ([EndDate], [EventNumber], [Slug], [Title])
GO
CREATE UNIQUE NONCLUSTERED INDEX [UX_Events_Brand_EventNumber] ON [dbo].[Events] ([BrandID], [EventNumber]) WHERE ([EventNumber] IS NOT NULL)
GO
CREATE NONCLUSTERED INDEX [IX_Events_VenueID] ON [dbo].[Events] ([VenueID])
GO
ALTER TABLE [dbo].[Events] ADD CONSTRAINT [FK_Events_Brands] FOREIGN KEY ([BrandID]) REFERENCES [dbo].[Brands] ([ID])
GO
ALTER TABLE [dbo].[Events] ADD CONSTRAINT [FK_Events_Status] FOREIGN KEY ([Status]) REFERENCES [dbo].[Status] ([ID])
GO
ALTER TABLE [dbo].[Events] ADD CONSTRAINT [FK_Events_Venues] FOREIGN KEY ([VenueID]) REFERENCES [dbo].[Venues] ([ID])
GO
