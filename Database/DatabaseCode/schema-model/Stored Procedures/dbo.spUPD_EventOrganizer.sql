SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_EventOrganizer]
    @EventOrganizerID int,
    @EventID int,
    @Name nvarchar(200),
    @Email nvarchar(300),
    @XHandle varchar(50),
    @LinkedInUrl nvarchar(500),
    @WebsiteUrl nvarchar(500),
    @SortOrder smallint
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[EventOrganizers]
    SET [EventID] = @EventID,
        [Name] = @Name,
        [Email] = @Email,
        [XHandle] = @XHandle,
        [LinkedInUrl] = @LinkedInUrl,
        [WebsiteUrl] = @WebsiteUrl,
        [SortOrder] = @SortOrder
    WHERE [ID] = @EventOrganizerID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
