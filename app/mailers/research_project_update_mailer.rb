class ResearchProjectUpdateMailer < ApplicationMailer
  def new_update(update, recipient)
    @update = update
    @research_project = update.research_project
    @recipient = recipient
    @body_excerpt = plain_excerpt(update.body)

    mail(
      to: @recipient.email,
      subject: t("journey.research.timeline.mailer.new_update.subject", title: @research_project.title)
    )
  end

  def new_comment(comment, recipient)
    @comment = comment
    @update = comment.research_project_update
    @research_project = @update.research_project
    @recipient = recipient
    @body_excerpt = plain_excerpt(comment.body)

    mail(
      to: @recipient.email,
      subject: t("journey.research.timeline.mailer.new_comment.subject", title: @research_project.title)
    )
  end

  private

  def plain_excerpt(html)
    ActionView::Base.full_sanitizer.sanitize(html.to_s).gsub("&nbsp;", " ").squish.truncate(500)
  end
end
