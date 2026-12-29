SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [dbo].[spINS_EventPageSetting]
    @EventID int,
    @Layout varchar(10) = 'poster',
    @ColorPrimary char(7) = NULL,
    @ColorSecondary char(7) = NULL,
    @ColorButton char(7) = NULL,
    @ColorLink char(7) = NULL,
    @LogoUrl nvarchar(500) = NULL,
    @RegistrationType varchar(10) = NULL,
    @RegistrationUrl nvarchar(500) = NULL,
    @PreconRegistrationType varchar(10) = NULL,
    @PreconRegistrationUrl nvarchar(500) = NULL,
    @SponsorPaymentType varchar(10) = NULL,
    @SponsorPaymentUrl nvarchar(500) = NULL,
    @SponsorshipPlan nvarchar(max) = NULL,
    @CallForSpeakersUrl nvarchar(500) = NULL,
    @CallForSpeakersEndDate date = NULL,
    @SessionizeSpeakersUrl nvarchar(500) = NULL,
    @SessionizeSessionsUrl nvarchar(500) = NULL,
    @SessionizeScheduleUrl nvarchar(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO [dbo].[EventPageSettings]
    (
        [EventID],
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
    )
    VALUES
    (
        @EventID,
        @Layout,
        @ColorPrimary,
        @ColorSecondary,
        @ColorButton,
        @ColorLink,
        @LogoUrl,
        @RegistrationType,
        @RegistrationUrl,
        @PreconRegistrationType,
        @PreconRegistrationUrl,
        @SponsorPaymentType,
        @SponsorPaymentUrl,
        @SponsorshipPlan,
        @CallForSpeakersUrl,
        @CallForSpeakersEndDate,
        @SessionizeSpeakersUrl,
        @SessionizeSessionsUrl,
        @SessionizeScheduleUrl
    );
END;
GO
