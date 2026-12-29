CREATE TABLE [dbo].[Venues]
(
[ID] [int] NOT NULL IDENTITY(1, 1),
[Name] [nvarchar] (200) NOT NULL,
[AddressLine1] [nvarchar] (200) NULL,
[AddressLine2] [nvarchar] (200) NULL,
[City] [nvarchar] (100) NULL,
[Region] [nvarchar] (100) NULL,
[PostalCode] [nvarchar] (20) NULL,
[Country] [nvarchar] (100) NULL,
[MapUrl] [nvarchar] (500) NULL,
[MapEmbedUrl] [nvarchar] (500) NULL,
[ParkingNotes] [nvarchar] (max) NULL,
[HotelNotes] [nvarchar] (max) NULL
)
GO
ALTER TABLE [dbo].[Venues] ADD CONSTRAINT [PK_Venues] PRIMARY KEY CLUSTERED ([ID])
GO
