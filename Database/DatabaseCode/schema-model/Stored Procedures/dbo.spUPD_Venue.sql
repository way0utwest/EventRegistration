SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_Venue]
    @VenueID int,
    @Name nvarchar(200),
    @AddressLine1 nvarchar(200),
    @AddressLine2 nvarchar(200),
    @City nvarchar(100),
    @Region nvarchar(100),
    @PostalCode nvarchar(20),
    @Country nvarchar(100),
    @MapUrl nvarchar(500),
    @MapEmbedUrl nvarchar(500),
    @ParkingNotes nvarchar(max),
    @HotelNotes nvarchar(max)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Venues]
    SET [Name] = @Name,
        [AddressLine1] = @AddressLine1,
        [AddressLine2] = @AddressLine2,
        [City] = @City,
        [Region] = @Region,
        [PostalCode] = @PostalCode,
        [Country] = @Country,
        [MapUrl] = @MapUrl,
        [MapEmbedUrl] = @MapEmbedUrl,
        [ParkingNotes] = @ParkingNotes,
        [HotelNotes] = @HotelNotes
    WHERE [ID] = @VenueID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
