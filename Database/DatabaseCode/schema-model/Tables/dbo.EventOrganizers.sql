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
ALTER TABLE [dbo].[EventOrganizers] ADD CONSTRAINT [PK_EventOrganizers] PRIMARY KEY CLUSTERED ([ID])
GO
CREATE NONCLUSTERED INDEX [IX_EventOrganizers_EventID] ON [dbo].[EventOrganizers] ([EventID])
GO
ALTER TABLE [dbo].[EventOrganizers] ADD CONSTRAINT [FK_EventOrganizers_Events] FOREIGN KEY ([EventID]) REFERENCES [dbo].[Events] ([ID])
GO
