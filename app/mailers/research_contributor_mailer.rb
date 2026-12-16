class ResearchContributorMailer < ApplicationMailer
  def added_notification(contributor)
    @contributor = contributor
    @contributable = contributor.contributable
    @owner = @contributable&.user
    @title = contributor.contributable_title

    mail(
      to: @contributor.email,
      subject: t("research_collaboration.mailer.added_notification.subject", title: @title)
    )
  end

  def invitation_pending(contributor)
    @contributor = contributor
    @contributable = contributor.contributable
    @owner = @contributable&.user
    @title = contributor.contributable_title

    mail(
      to: @contributor.user.email,
      subject: t("research_collaboration.mailer.invitation_pending.subject", title: @title)
    )
  end
end
