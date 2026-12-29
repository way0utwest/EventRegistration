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
ALTER TABLE [dbo].[SponsorLevels] ADD CONSTRAINT [PK_SponsorLevels] PRIMARY KEY CLUSTERED ([ID])
GO
CREATE NONCLUSTERED INDEX [IX_SponsorLevels_EventID] ON [dbo].[SponsorLevels] ([EventID])
GO
ALTER TABLE [dbo].[SponsorLevels] ADD CONSTRAINT [FK_SponsorLevels_Events] FOREIGN KEY ([EventID]) REFERENCES [dbo].[Events] ([ID])
GO
