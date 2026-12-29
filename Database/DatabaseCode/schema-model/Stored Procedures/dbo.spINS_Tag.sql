SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_Tag]
    @Name nvarchar(100)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Tags]
    (
        [Name]
    )
    VALUES
    (
        @Name
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [TagID];
END;
GO
