SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_Status]
    @StatusID int,
    @Description varchar(50),
    @Active bit
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Status]
    SET [Description] = @Description,
        [Active] = @Active
    WHERE [ID] = @StatusID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
