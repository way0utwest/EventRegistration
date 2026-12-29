SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spUPD_EventPageSetting]
    @EventID int,
    @Layout varchar(10),
    @ColorPrimary char(7),
    @ColorSecondary char(7),
    @ColorButton char(7),
    @ColorLink char(7),
    @LogoUrl nvarchar(500),
    @RegistrationType varchar(10),
    @RegistrationUrl nvarchar(500),
    @PreconRegistrationType varchar(10),
    @PreconRegistrationUrl nvarchar(500),
    @SponsorPaymentType varchar(10),
    @SponsorPaymentUrl nvarchar(500),
    @SponsorshipPlan nvarchar(max),
    @CallForSpeakersUrl nvarchar(500),
    @CallForSpeakersEndDate date,
    @SessionizeSpeakersUrl nvarchar(500),
    @SessionizeSessionsUrl nvarchar(500),
    @SessionizeScheduleUrl nvarchar(500)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE [dbo].[EventPageSettings]
    SET [Layout] = @Layout,
        [ColorPrimary] = @ColorPrimary,
        [ColorSecondary] = @ColorSecondary,
        [ColorButton] = @ColorButton,
        [ColorLink] = @ColorLink,
        [LogoUrl] = @LogoUrl,
        [RegistrationType] = @RegistrationType,
        [RegistrationUrl] = @RegistrationUrl,
        [PreconRegistrationType] = @PreconRegistrationType,
        [PreconRegistrationUrl] = @PreconRegistrationUrl,
        [SponsorPaymentType] = @SponsorPaymentType,
        [SponsorPaymentUrl] = @SponsorPaymentUrl,
        [SponsorshipPlan] = @SponsorshipPlan,
        [CallForSpeakersUrl] = @CallForSpeakersUrl,
        [CallForSpeakersEndDate] = @CallForSpeakersEndDate,
        [SessionizeSpeakersUrl] = @SessionizeSpeakersUrl,
        [SessionizeSessionsUrl] = @SessionizeSessionsUrl,
        [SessionizeScheduleUrl] = @SessionizeScheduleUrl
    WHERE [EventID] = @EventID;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO
