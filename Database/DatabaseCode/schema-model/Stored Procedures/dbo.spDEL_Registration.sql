SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spDEL_Registration]
    @RegistrationID int
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM [dbo].[Registration]
    WHERE [ID] = @RegistrationID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
