SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_EventOrganizer]
    @EventID int,
    @Name nvarchar(200),
    @Email nvarchar(300) = NULL,
    @XHandle varchar(50) = NULL,
    @LinkedInUrl nvarchar(500) = NULL,
    @WebsiteUrl nvarchar(500) = NULL,
    @SortOrder smallint = 0
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[EventOrganizers]
    (
        [EventID],
        [Name],
        [Email],
        [XHandle],
        [LinkedInUrl],
        [WebsiteUrl],
        [SortOrder]
    )
    VALUES
    (
        @EventID,
        @Name,
        @Email,
        @XHandle,
        @LinkedInUrl,
        @WebsiteUrl,
        @SortOrder
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [EventOrganizerID];
END;
GO
