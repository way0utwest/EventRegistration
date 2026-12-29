CREATE TABLE [dbo].[tblUserLinkType]
(
[UserLinkTypeID] [int] NOT NULL,
[Name] [nvarchar] (50) NOT NULL,
[UrlPrefix] [nvarchar] (200) NULL,
[SortOrder] [smallint] NOT NULL CONSTRAINT [DF_UserLinkType_SortOrder] DEFAULT ((0)),
[IsActive] [bit] NOT NULL CONSTRAINT [DF_UserLinkType_IsActive] DEFAULT ((1))
)
GO
ALTER TABLE [dbo].[tblUserLinkType] ADD CONSTRAINT [UserLinkTypePK] PRIMARY KEY CLUSTERED ([UserLinkTypeID])
GO
ALTER TABLE [dbo].[tblUserLinkType] ADD CONSTRAINT [UQ_UserLinkType_Name] UNIQUE NONCLUSTERED ([Name])
GO
