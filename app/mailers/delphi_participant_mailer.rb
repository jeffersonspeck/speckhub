class DelphiParticipantMailer < ApplicationMailer
  def invitation(participant)
    @participant = participant
    @delphi_study = participant.delphi_study
    @research_project = @delphi_study.research_project
    @owner = @research_project.user

    mail(to: @participant.email, subject: t("journey.research.delphi.mailer.invitation.subject", title: @delphi_study.title))
  end

  def round_opened(participant, round)
    @participant = participant
    @delphi_study = participant.delphi_study
    @round = round

    mail(to: @participant.email, subject: t("journey.research.delphi.mailer.round_opened.subject", title: @delphi_study.title, number: round.number))
  end
end
