SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_Event]
    @BrandID int,
    @EventNumber int = NULL,
    @Slug varchar(100),
    @Title nvarchar(200),
    @Description nvarchar(max) = NULL,
    @StartDate datetime2(0),
    @EndDate datetime2(0),
    @TimeZoneId varchar(50),
    @IsVirtual bit = 0,
    @VenueID int = NULL,
    @Capacity smallint = NULL,
    @LunchPrice decimal(10,2) = NULL,
    @Currency char(3) = 'USD',
    @Deadline datetime2(0) = NULL,
    @Status int
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[Events]
    (
        [BrandID],
        [EventNumber],
        [Slug],
        [Title],
        [Description],
        [StartDate],
        [EndDate],
        [TimeZoneId],
        [IsVirtual],
        [VenueID],
        [Capacity],
        [LunchPrice],
        [Currency],
        [Deadline],
        [Status]
    )
    VALUES
    (
        @BrandID,
        @EventNumber,
        @Slug,
        @Title,
        @Description,
        @StartDate,
        @EndDate,
        @TimeZoneId,
        @IsVirtual,
        @VenueID,
        @Capacity,
        @LunchPrice,
        @Currency,
        @Deadline,
        @Status
    );

    SELECT CAST(SCOPE_IDENTITY() AS int) AS [EventID];
END;
GO
