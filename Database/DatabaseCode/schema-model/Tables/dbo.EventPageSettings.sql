CREATE TABLE [dbo].[EventPageSettings]
(
[EventID] [int] NOT NULL,
[Layout] [varchar] (10) NOT NULL CONSTRAINT [DF_EventPageSettings_Layout] DEFAULT ('poster'),
[ColorPrimary] [char] (7) NULL,
[ColorSecondary] [char] (7) NULL,
[ColorButton] [char] (7) NULL,
[ColorLink] [char] (7) NULL,
[LogoUrl] [nvarchar] (500) NULL,
[RegistrationType] [varchar] (10) NULL,
[RegistrationUrl] [nvarchar] (500) NULL,
[PreconRegistrationType] [varchar] (10) NULL,
[PreconRegistrationUrl] [nvarchar] (500) NULL,
[SponsorPaymentType] [varchar] (10) NULL,
[SponsorPaymentUrl] [nvarchar] (500) NULL,
[SponsorshipPlan] [nvarchar] (max) NULL,
[CallForSpeakersUrl] [nvarchar] (500) NULL,
[CallForSpeakersEndDate] [date] NULL,
[SessionizeSpeakersUrl] [nvarchar] (500) NULL,
[SessionizeSessionsUrl] [nvarchar] (500) NULL,
[SessionizeScheduleUrl] [nvarchar] (500) NULL
)
GO
ALTER TABLE [dbo].[EventPageSettings] ADD CONSTRAINT [CK_EventPageSettings_Layout] CHECK (([Layout]='tabs' OR [Layout]='rail' OR [Layout]='poster'))
GO
ALTER TABLE [dbo].[EventPageSettings] ADD CONSTRAINT [CK_EventPageSettings_RegistrationType] CHECK (([RegistrationType]='internal' OR [RegistrationType]='zeffy' OR [RegistrationType]='eventbrite' OR [RegistrationType]='link'))
GO
ALTER TABLE [dbo].[EventPageSettings] ADD CONSTRAINT [CK_EventPageSettings_PreconRegistrationType] CHECK (([PreconRegistrationType]='zeffy' OR [PreconRegistrationType]='eventbrite' OR [PreconRegistrationType]='link'))
GO
ALTER TABLE [dbo].[EventPageSettings] ADD CONSTRAINT [CK_EventPageSettings_SponsorPaymentType] CHECK (([SponsorPaymentType]='zeffy' OR [SponsorPaymentType]='link'))
GO
ALTER TABLE [dbo].[EventPageSettings] ADD CONSTRAINT [PK_EventPageSettings] PRIMARY KEY CLUSTERED ([EventID])
GO
ALTER TABLE [dbo].[EventPageSettings] ADD CONSTRAINT [FK_EventPageSettings_Events] FOREIGN KEY ([EventID]) REFERENCES [dbo].[Events] ([ID])
GO
