SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_Registration]
    @RegistrationID int,
    @EventID int,
    @Email varchar(50),
    @Verified bit,
    @Payment numeric(4,4),
    @Currency int
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Registration]
    (
        [ID],
        [EventID],
        [Email],
        [Verified],
        [Payment],
        [Currency]
    )
    VALUES
    (
        @RegistrationID,
        @EventID,
        @Email,
        @Verified,
        @Payment,
        @Currency
    );
END;
GO
