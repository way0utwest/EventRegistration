SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spGET_Venue]
    @VenueID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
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
    FROM [dbo].[Venues]
    WHERE (@VenueID IS NULL OR [ID] = @VenueID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
