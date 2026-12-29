SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_Event]
    @EventID int,
    @BrandID int,
    @EventNumber int,
    @Slug varchar(100),
    @Title nvarchar(200),
    @Description nvarchar(max),
    @StartDate datetime2(0),
    @EndDate datetime2(0),
    @TimeZoneId varchar(50),
    @IsVirtual bit,
    @VenueID int,
    @Capacity smallint,
    @LunchPrice decimal(10,2),
    @Currency char(3),
    @Deadline datetime2(0),
    @Status int
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[Events]
    SET [BrandID] = @BrandID,
        [EventNumber] = @EventNumber,
        [Slug] = @Slug,
        [Title] = @Title,
        [Description] = @Description,
        [StartDate] = @StartDate,
        [EndDate] = @EndDate,
        [TimeZoneId] = @TimeZoneId,
        [IsVirtual] = @IsVirtual,
        [VenueID] = @VenueID,
        [Capacity] = @Capacity,
        [LunchPrice] = @LunchPrice,
        [Currency] = @Currency,
        [Deadline] = @Deadline,
        [Status] = @Status
    WHERE [ID] = @EventID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
