CREATE TABLE [dbo].[tblUserLink]
(
[UserLinkID] [int] NOT NULL IDENTITY(1, 1),
[UserID] [int] NOT NULL,
[UserLinkTypeID] [int] NOT NULL,
[LinkValue] [nvarchar] (500) NOT NULL,
[SortOrder] [smallint] NOT NULL CONSTRAINT [DF_UserLink_SortOrder] DEFAULT ((0))
)
GO
ALTER TABLE [dbo].[tblUserLink] ADD CONSTRAINT [UserLinkPK] PRIMARY KEY CLUSTERED ([UserLinkID])
GO
ALTER TABLE [dbo].[tblUserLink] ADD CONSTRAINT [UQ_UserLink_User_Type_Value] UNIQUE NONCLUSTERED ([UserID], [UserLinkTypeID], [LinkValue])
GO
CREATE NONCLUSTERED INDEX [IX_UserLink_UserLinkTypeID] ON [dbo].[tblUserLink] ([UserLinkTypeID])
GO
ALTER TABLE [dbo].[tblUserLink] ADD CONSTRAINT [FK_User_UserLink_UserID] FOREIGN KEY ([UserID]) REFERENCES [dbo].[Users] ([ID])
GO
ALTER TABLE [dbo].[tblUserLink] ADD CONSTRAINT [FK_UserLinkType_UserLink_UserLinkTypeID] FOREIGN KEY ([UserLinkTypeID]) REFERENCES [dbo].[tblUserLinkType] ([UserLinkTypeID])
GO
