SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spDEL_PreconSpeaker]
    @PreconSpeakerID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[PreconSpeakers]
    WHERE [ID] = @PreconSpeakerID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
