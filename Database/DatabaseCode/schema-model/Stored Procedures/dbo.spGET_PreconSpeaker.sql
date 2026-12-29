SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spGET_PreconSpeaker]
    @PreconSpeakerID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [ID],
           [PreconID],
           [Name],
           [PhotoUrl],
           [Bio],
           [SortOrder]
    FROM [dbo].[PreconSpeakers]
    WHERE (@PreconSpeakerID IS NULL OR [ID] = @PreconSpeakerID)
    ORDER BY [ID]
    OPTION (RECOMPILE);
END;
GO
