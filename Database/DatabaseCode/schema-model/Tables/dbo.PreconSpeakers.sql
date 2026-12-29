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
ALTER TABLE [dbo].[PreconSpeakers] ADD CONSTRAINT [PK_PreconSpeakers] PRIMARY KEY CLUSTERED ([ID])
GO
CREATE NONCLUSTERED INDEX [IX_PreconSpeakers_PreconID] ON [dbo].[PreconSpeakers] ([PreconID])
GO
ALTER TABLE [dbo].[PreconSpeakers] ADD CONSTRAINT [FK_PreconSpeakers_Precons] FOREIGN KEY ([PreconID]) REFERENCES [dbo].[Precons] ([ID])
GO
