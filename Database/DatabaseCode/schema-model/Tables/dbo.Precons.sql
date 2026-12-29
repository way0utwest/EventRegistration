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
ALTER TABLE [dbo].[Precons] ADD CONSTRAINT [PK_Precons] PRIMARY KEY CLUSTERED ([ID])
GO
CREATE NONCLUSTERED INDEX [IX_Precons_EventID] ON [dbo].[Precons] ([EventID])
GO
ALTER TABLE [dbo].[Precons] ADD CONSTRAINT [FK_Precons_Events] FOREIGN KEY ([EventID]) REFERENCES [dbo].[Events] ([ID])
GO
