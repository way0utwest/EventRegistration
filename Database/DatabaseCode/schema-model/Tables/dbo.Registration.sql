CREATE TABLE [dbo].[Registration]
(
[ID] [int] NOT NULL,
[EventID] [int] NOT NULL,
[Email] [varchar] (50) NOT NULL,
[Verified] [bit] NOT NULL,
[Payment] [numeric] (4, 4) NOT NULL,
[Currency] [int] NOT NULL
)
GO
ALTER TABLE [dbo].[Registration] ADD CONSTRAINT [PK__EventReg__3214EC27AFCE2E34] PRIMARY KEY CLUSTERED ([ID])
GO
