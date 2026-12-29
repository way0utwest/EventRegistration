SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_Status]
    @StatusID int,
    @Description varchar(50),
    @Active bit
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Status]
    (
        [ID],
        [Description],
        [Active]
    )
    VALUES
    (
        @StatusID,
        @Description,
        @Active
    );
END;
GO
