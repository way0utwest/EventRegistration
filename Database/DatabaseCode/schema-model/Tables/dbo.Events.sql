CREATE TABLE [dbo].[Events]
(
[ID] [int] NOT NULL,
[Title] [varchar] (200) NOT NULL,
[Description] [varchar] (1000) NOT NULL,
[StartDate] [datetime] NOT NULL,
[EndDate] [datetime] NOT NULL,
[Capacity] [smallint] NOT NULL,
[Deadline] [datetime] NOT NULL,
[Status] [int] NOT NULL
)
GO
