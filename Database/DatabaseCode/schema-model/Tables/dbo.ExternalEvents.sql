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
ALTER TABLE [dbo].[ExternalEvents] ADD CONSTRAINT [CK_ExternalEvents_Dates] CHECK (([EndDate]>=[StartDate]))
GO
ALTER TABLE [dbo].[ExternalEvents] ADD CONSTRAINT [PK_ExternalEvents] PRIMARY KEY CLUSTERED ([ID])
GO
CREATE NONCLUSTERED INDEX [IX_ExternalEvents_Brand_EndDate] ON [dbo].[ExternalEvents] ([BrandID], [EndDate])
GO
ALTER TABLE [dbo].[ExternalEvents] ADD CONSTRAINT [FK_ExternalEvents_Brands] FOREIGN KEY ([BrandID]) REFERENCES [dbo].[Brands] ([ID])
GO
