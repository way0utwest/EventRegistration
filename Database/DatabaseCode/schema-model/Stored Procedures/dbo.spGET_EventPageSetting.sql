SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spGET_EventPageSetting]
    @EventID int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT [EventID],
           [Layout],
           [ColorPrimary],
           [ColorSecondary],
           [ColorButton],
           [ColorLink],
           [LogoUrl],
           [RegistrationType],
           [RegistrationUrl],
           [PreconRegistrationType],
           [PreconRegistrationUrl],
           [SponsorPaymentType],
           [SponsorPaymentUrl],
           [SponsorshipPlan],
           [CallForSpeakersUrl],
           [CallForSpeakersEndDate],
           [SessionizeSpeakersUrl],
           [SessionizeSessionsUrl],
           [SessionizeScheduleUrl]
    FROM [dbo].[EventPageSettings]
    WHERE (@EventID IS NULL OR [EventID] = @EventID)
    ORDER BY [EventID]
    OPTION (RECOMPILE);
END;
GO
