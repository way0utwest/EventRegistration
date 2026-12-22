CREATE TABLE [dbo].[Status]
(
[ID] [int] NOT NULL,
[Description] [varchar] (50) NOT NULL,
[Active] [bit] NOT NULL
)
GO
ALTER TABLE [dbo].[Status] ADD CONSTRAINT [PK__Status__3214EC27058545A8] PRIMARY KEY CLUSTERED ([ID])
GO
