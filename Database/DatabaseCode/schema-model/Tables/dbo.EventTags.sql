CREATE TABLE [dbo].[EventTags]
(
[EventID] [int] NOT NULL,
[TagID] [int] NOT NULL
)
GO
ALTER TABLE [dbo].[EventTags] ADD CONSTRAINT [PK_EventTags] PRIMARY KEY CLUSTERED ([EventID], [TagID])
GO
CREATE NONCLUSTERED INDEX [IX_EventTags_TagID] ON [dbo].[EventTags] ([TagID])
GO
ALTER TABLE [dbo].[EventTags] ADD CONSTRAINT [FK_EventTags_Events] FOREIGN KEY ([EventID]) REFERENCES [dbo].[Events] ([ID])
GO
ALTER TABLE [dbo].[EventTags] ADD CONSTRAINT [FK_EventTags_Tags] FOREIGN KEY ([TagID]) REFERENCES [dbo].[Tags] ([ID])
GO
