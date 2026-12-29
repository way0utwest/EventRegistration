SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_User]
    @UserID int,
    @NAME varchar(100),
    @email varchar(300)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Users]
    SET [NAME] = @NAME,
        [email] = @email
    WHERE [ID] = @UserID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
