class ReadingCircleMailer < ApplicationMailer
  def invitation(participant)
    @participant = participant
    @reading_circle = participant.reading_circle
    @owner = @reading_circle.user

    mail(to: @participant.email, subject: t("reading_circles.mailer.invitation.subject", title: @reading_circle.title))
  end
end
