SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_Registration]
    @RegistrationID int,
    @EventID int,
    @Email varchar(50),
    @Verified bit,
    @Payment numeric(4,4),
    @Currency int
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Registration]
    SET [EventID] = @EventID,
        [Email] = @Email,
        [Verified] = @Verified,
        [Payment] = @Payment,
        [Currency] = @Currency
    WHERE [ID] = @RegistrationID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
