SET NUMERIC_ROUNDABORT OFF
GO
SET ANSI_PADDING, ANSI_WARNINGS, CONCAT_NULL_YIELDS_NULL, ARITHABORT, QUOTED_IDENTIFIER, ANSI_NULLS ON
GO
PRINT N'Creating [dbo].[tblUserLink]'
GO
CREATE TABLE [dbo].[tblUserLink]
(
[UserLinkID] [int] NOT NULL IDENTITY(1, 1),
[UserID] [int] NOT NULL,
[UserLinkTypeID] [int] NOT NULL,
[LinkValue] [nvarchar] (500) NOT NULL,
[SortOrder] [smallint] NOT NULL CONSTRAINT [DF_UserLink_SortOrder] DEFAULT ((0))
)
GO
PRINT N'Creating primary key [UserLinkPK] on [dbo].[tblUserLink]'
GO
ALTER TABLE [dbo].[tblUserLink] ADD CONSTRAINT [UserLinkPK] PRIMARY KEY CLUSTERED ([UserLinkID])
GO
PRINT N'Adding constraints to [dbo].[tblUserLink]'
GO
ALTER TABLE [dbo].[tblUserLink] ADD CONSTRAINT [UQ_UserLink_User_Type_Value] UNIQUE NONCLUSTERED ([UserID], [UserLinkTypeID], [LinkValue])
GO
PRINT N'Creating index [IX_UserLink_UserLinkTypeID] on [dbo].[tblUserLink]'
GO
CREATE NONCLUSTERED INDEX [IX_UserLink_UserLinkTypeID] ON [dbo].[tblUserLink] ([UserLinkTypeID])
GO
PRINT N'Creating [dbo].[tblUserLinkType]'
GO
CREATE TABLE [dbo].[tblUserLinkType]
(
[UserLinkTypeID] [int] NOT NULL,
[Name] [nvarchar] (50) NOT NULL,
[UrlPrefix] [nvarchar] (200) NULL,
[SortOrder] [smallint] NOT NULL CONSTRAINT [DF_UserLinkType_SortOrder] DEFAULT ((0)),
[IsActive] [bit] NOT NULL CONSTRAINT [DF_UserLinkType_IsActive] DEFAULT ((1))
)
GO
PRINT N'Creating primary key [UserLinkTypePK] on [dbo].[tblUserLinkType]'
GO
ALTER TABLE [dbo].[tblUserLinkType] ADD CONSTRAINT [UserLinkTypePK] PRIMARY KEY CLUSTERED ([UserLinkTypeID])
GO
PRINT N'Adding constraints to [dbo].[tblUserLinkType]'
GO
ALTER TABLE [dbo].[tblUserLinkType] ADD CONSTRAINT [UQ_UserLinkType_Name] UNIQUE NONCLUSTERED ([Name])
GO
PRINT N'Creating [dbo].[spDEL_UserLink]'
GO
CREATE PROCEDURE [dbo].[spDEL_UserLink]
    @UserLinkID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[tblUserLink]
    WHERE [UserLinkID] = @UserLinkID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spDEL_UserLinkType]'
GO
CREATE PROCEDURE [dbo].[spDEL_UserLinkType]
    @UserLinkTypeID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[tblUserLinkType]
    WHERE [UserLinkTypeID] = @UserLinkTypeID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spGET_UserLink]'
GO
CREATE PROCEDURE [dbo].[spGET_UserLink]
    @UserLinkID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [UserLinkID],
           [UserID],
           [UserLinkTypeID],
           [LinkValue],
           [SortOrder]
    FROM [dbo].[tblUserLink]
    WHERE (@UserLinkID IS NULL OR [UserLinkID] = @UserLinkID)
    ORDER BY [UserLinkID]
    OPTION (RECOMPILE);
END;
GO
PRINT N'Creating [dbo].[spGET_UserLinkType]'
GO
CREATE PROCEDURE [dbo].[spGET_UserLinkType]
    @UserLinkTypeID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [UserLinkTypeID],
           [Name],
           [UrlPrefix],
           [SortOrder],
           [IsActive]
    FROM [dbo].[tblUserLinkType]
    WHERE (@UserLinkTypeID IS NULL OR [UserLinkTypeID] = @UserLinkTypeID)
    ORDER BY [UserLinkTypeID]
    OPTION (RECOMPILE);
END;
GO
PRINT N'Creating [dbo].[spINS_UserLink]'
GO
CREATE PROCEDURE [dbo].[spINS_UserLink]
    @UserID int,
    @UserLinkTypeID int,
    @LinkValue nvarchar(500),
    @SortOrder smallint = 0
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[tblUserLink]
    (
        [UserID],
        [UserLinkTypeID],
        [LinkValue],
        [SortOrder]
    )
    VALUES
    (
        @UserID,
        @UserLinkTypeID,
        @LinkValue,
        @SortOrder
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [UserLinkID];
END;
GO
PRINT N'Creating [dbo].[spINS_UserLinkType]'
GO
CREATE PROCEDURE [dbo].[spINS_UserLinkType]
    @UserLinkTypeID int,
    @Name nvarchar(50),
    @UrlPrefix nvarchar(200) = NULL,
    @SortOrder smallint = 0,
    @IsActive bit = 1
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[tblUserLinkType]
    (
        [UserLinkTypeID],
        [Name],
        [UrlPrefix],
        [SortOrder],
        [IsActive]
    )
    VALUES
    (
        @UserLinkTypeID,
        @Name,
        @UrlPrefix,
        @SortOrder,
        @IsActive
    );
END;
GO
PRINT N'Creating [dbo].[spUPD_UserLink]'
GO
CREATE PROCEDURE [dbo].[spUPD_UserLink]
    @UserLinkID int,
    @UserID int,
    @UserLinkTypeID int,
    @LinkValue nvarchar(500),
    @SortOrder smallint
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[tblUserLink]
    SET [UserID] = @UserID,
        [UserLinkTypeID] = @UserLinkTypeID,
        [LinkValue] = @LinkValue,
        [SortOrder] = @SortOrder
    WHERE [UserLinkID] = @UserLinkID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Creating [dbo].[spUPD_UserLinkType]'
GO
CREATE PROCEDURE [dbo].[spUPD_UserLinkType]
    @UserLinkTypeID int,
    @Name nvarchar(50),
    @UrlPrefix nvarchar(200),
    @SortOrder smallint,
    @IsActive bit
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[tblUserLinkType]
    SET [Name] = @Name,
        [UrlPrefix] = @UrlPrefix,
        [SortOrder] = @SortOrder,
        [IsActive] = @IsActive
    WHERE [UserLinkTypeID] = @UserLinkTypeID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
PRINT N'Adding foreign keys to [dbo].[tblUserLink]'
GO
ALTER TABLE [dbo].[tblUserLink] ADD CONSTRAINT [FK_UserLinkType_UserLink_UserLinkTypeID] FOREIGN KEY ([UserLinkTypeID]) REFERENCES [dbo].[tblUserLinkType] ([UserLinkTypeID])
GO
ALTER TABLE [dbo].[tblUserLink] ADD CONSTRAINT [FK_User_UserLink_UserID] FOREIGN KEY ([UserID]) REFERENCES [dbo].[Users] ([ID])
GO

SET NUMERIC_ROUNDABORT OFF
GO
SET ANSI_PADDING, ANSI_WARNINGS, CONCAT_NULL_YIELDS_NULL, ARITHABORT, QUOTED_IDENTIFIER, ANSI_NULLS, NOCOUNT ON
GO
SET DATEFORMAT YMD
GO
SET XACT_ABORT ON
GO

PRINT(N'Add 9 rows to [dbo].[tblUserLinkType]')
INSERT INTO [dbo].[tblUserLinkType] ([UserLinkTypeID], [Name], [UrlPrefix], [SortOrder], [IsActive]) VALUES (1, N'LinkedIn', N'https://www.linkedin.com/in/', 1, 1)
INSERT INTO [dbo].[tblUserLinkType] ([UserLinkTypeID], [Name], [UrlPrefix], [SortOrder], [IsActive]) VALUES (2, N'X', N'https://x.com/', 2, 1)
INSERT INTO [dbo].[tblUserLinkType] ([UserLinkTypeID], [Name], [UrlPrefix], [SortOrder], [IsActive]) VALUES (3, N'Bluesky', N'https://bsky.app/profile/', 3, 1)
INSERT INTO [dbo].[tblUserLinkType] ([UserLinkTypeID], [Name], [UrlPrefix], [SortOrder], [IsActive]) VALUES (4, N'Mastodon', NULL, 4, 1)
INSERT INTO [dbo].[tblUserLinkType] ([UserLinkTypeID], [Name], [UrlPrefix], [SortOrder], [IsActive]) VALUES (5, N'YouTube', NULL, 5, 1)
INSERT INTO [dbo].[tblUserLinkType] ([UserLinkTypeID], [Name], [UrlPrefix], [SortOrder], [IsActive]) VALUES (6, N'GitHub', N'https://github.com/', 6, 1)
INSERT INTO [dbo].[tblUserLinkType] ([UserLinkTypeID], [Name], [UrlPrefix], [SortOrder], [IsActive]) VALUES (7, N'Blog', NULL, 7, 1)
INSERT INTO [dbo].[tblUserLinkType] ([UserLinkTypeID], [Name], [UrlPrefix], [SortOrder], [IsActive]) VALUES (8, N'Website', NULL, 8, 1)
INSERT INTO [dbo].[tblUserLinkType] ([UserLinkTypeID], [Name], [UrlPrefix], [SortOrder], [IsActive]) VALUES (9, N'Sessionize', N'https://sessionize.com/', 9, 1)

