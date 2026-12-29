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
ALTER TABLE [dbo].[Sponsors] ADD CONSTRAINT [PK_Sponsors] PRIMARY KEY CLUSTERED ([ID])
GO
CREATE NONCLUSTERED INDEX [IX_Sponsors_SponsorLevelID] ON [dbo].[Sponsors] ([SponsorLevelID])
GO
ALTER TABLE [dbo].[Sponsors] ADD CONSTRAINT [FK_Sponsors_SponsorLevels] FOREIGN KEY ([SponsorLevelID]) REFERENCES [dbo].[SponsorLevels] ([ID])
GO
