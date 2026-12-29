SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_Venue]
    @Name nvarchar(200),
    @AddressLine1 nvarchar(200) = NULL,
    @AddressLine2 nvarchar(200) = NULL,
    @City nvarchar(100) = NULL,
    @Region nvarchar(100) = NULL,
    @PostalCode nvarchar(20) = NULL,
    @Country nvarchar(100) = NULL,
    @MapUrl nvarchar(500) = NULL,
    @MapEmbedUrl nvarchar(500) = NULL,
    @ParkingNotes nvarchar(max) = NULL,
    @HotelNotes nvarchar(max) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Venues]
    (
        [Name],
        [AddressLine1],
        [AddressLine2],
        [City],
        [Region],
        [PostalCode],
        [Country],
        [MapUrl],
        [MapEmbedUrl],
        [ParkingNotes],
        [HotelNotes]
    )
    VALUES
    (
        @Name,
        @AddressLine1,
        @AddressLine2,
        @City,
        @Region,
        @PostalCode,
        @Country,
        @MapUrl,
        @MapEmbedUrl,
        @ParkingNotes,
        @HotelNotes
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [VenueID];
END;
GO
