CREATE TABLE [dbo].[Brands]
(
[ID] [int] NOT NULL IDENTITY(1, 1),
[Name] [nvarchar] (100) NOT NULL,
[Slug] [varchar] (50) NOT NULL,
[HostName] [varchar] (253) NOT NULL,
[LogoUrl] [nvarchar] (500) NULL,
[ColorPrimary] [char] (7) NOT NULL,
[ColorSecondary] [char] (7) NOT NULL,
[ColorButton] [char] (7) NOT NULL,
[ColorLink] [char] (7) NOT NULL,
[ContactEmail] [nvarchar] (300) NULL,
[PrivacyUrl] [nvarchar] (500) NULL,
[CodeOfConductUrl] [nvarchar] (500) NULL,
[IsActive] [bit] NOT NULL CONSTRAINT [DF_Brands_IsActive] DEFAULT ((1))
)
GO
ALTER TABLE [dbo].[Brands] ADD CONSTRAINT [PK_Brands] PRIMARY KEY CLUSTERED ([ID])
GO
ALTER TABLE [dbo].[Brands] ADD CONSTRAINT [UQ_Brands_HostName] UNIQUE NONCLUSTERED ([HostName])
GO
ALTER TABLE [dbo].[Brands] ADD CONSTRAINT [UQ_Brands_Slug] UNIQUE NONCLUSTERED ([Slug])
GO
