SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_User]
    @UserID int,
    @NAME varchar(100),
    @email varchar(300)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Users]
    (
        [ID],
        [NAME],
        [email]
    )
    VALUES
    (
        @UserID,
        @NAME,
        @email
    );
END;
GO
