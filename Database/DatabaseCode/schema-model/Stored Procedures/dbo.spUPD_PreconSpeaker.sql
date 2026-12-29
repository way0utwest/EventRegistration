SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_PreconSpeaker]
    @PreconSpeakerID int,
    @PreconID int,
    @Name nvarchar(200),
    @PhotoUrl nvarchar(500),
    @Bio nvarchar(max),
    @SortOrder smallint
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[PreconSpeakers]
    SET [PreconID] = @PreconID,
        [Name] = @Name,
        [PhotoUrl] = @PhotoUrl,
        [Bio] = @Bio,
        [SortOrder] = @SortOrder
    WHERE [ID] = @PreconSpeakerID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
