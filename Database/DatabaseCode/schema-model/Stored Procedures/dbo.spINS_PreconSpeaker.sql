SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_PreconSpeaker]
    @PreconID int,
    @Name nvarchar(200),
    @PhotoUrl nvarchar(500) = NULL,
    @Bio nvarchar(max) = NULL,
    @SortOrder smallint = 0
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[PreconSpeakers]
    (
        [PreconID],
        [Name],
        [PhotoUrl],
        [Bio],
        [SortOrder]
    )
    VALUES
    (
        @PreconID,
        @Name,
        @PhotoUrl,
        @Bio,
        @SortOrder
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [PreconSpeakerID];
END;
GO
