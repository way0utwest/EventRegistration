SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_Tag]
    @TagID int,
    @Name nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Tags]
    SET [Name] = @Name
    WHERE [ID] = @TagID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
