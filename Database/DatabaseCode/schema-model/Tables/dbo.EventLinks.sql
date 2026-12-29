CREATE TABLE [dbo].[EventLinks]
(
[ID] [int] NOT NULL IDENTITY(1, 1),
[EventID] [int] NOT NULL,
[LinkType] [varchar] (20) NOT NULL,
[Url] [nvarchar] (500) NOT NULL,
[SortOrder] [smallint] NOT NULL CONSTRAINT [DF_EventLinks_SortOrder] DEFAULT ((0))
)
GO
ALTER TABLE [dbo].[EventLinks] ADD CONSTRAINT [PK_EventLinks] PRIMARY KEY CLUSTERED ([ID])
GO
CREATE NONCLUSTERED INDEX [IX_EventLinks_EventID] ON [dbo].[EventLinks] ([EventID])
GO
ALTER TABLE [dbo].[EventLinks] ADD CONSTRAINT [FK_EventLinks_Events] FOREIGN KEY ([EventID]) REFERENCES [dbo].[Events] ([ID])
GO
