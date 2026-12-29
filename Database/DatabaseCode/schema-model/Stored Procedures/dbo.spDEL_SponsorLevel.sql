SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spDEL_SponsorLevel]
    @SponsorLevelID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[SponsorLevels]
    WHERE [ID] = @SponsorLevelID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
