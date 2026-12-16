class Notification < ApplicationRecord
  belongs_to :user
  belongs_to :actor, class_name: "User", optional: true
  belongs_to :notifiable, polymorphic: true, optional: true

  scope :unread, -> { where(read_at: nil) }
  scope :recent, -> { order(updated_at: :desc) }

  def read?
    read_at.present?
  end

  def mark_as_read!
    update_column(:read_at, Time.current) unless read?
  end

  def self.notify_research_update(update)
    project = update.research_project
    recipients = project.notifiable_users(exclude: update.user)
    title = I18n.t("notifications.research_project_update.title", project: project.title)
    url = Rails.application.routes.url_helpers.research_project_path(project, anchor: "update-#{update.id}")

    recipients.each do |recipient|
      create!(user: recipient, actor: update.user, notifiable: update, kind: "research_project_update",
              title: title, body_excerpt: plain_excerpt(update.body), url: url)
    end

    notify_followers_of_research_update(update) if update.user_id == project.user_id
  end

  def self.notify_research_comment(comment)
    update = comment.research_project_update
    project = update.research_project
    recipients = project.notifiable_users(exclude: comment.user)
    recipients |= [update.user] unless update.user_id == comment.user_id
    title = I18n.t("notifications.research_project_update_comment.title", project: project.title)
    url = Rails.application.routes.url_helpers.research_project_path(project, anchor: "comment-#{comment.id}")

    recipients.each do |recipient|
      create!(user: recipient, actor: comment.user, notifiable: comment, kind: "research_project_update_comment",
              title: title, body_excerpt: plain_excerpt(comment.body), url: url)
    end
  end

  def self.notify_discussion_comment(comment)
    discussion = comment.discussion
    recipient_ids = discussion.discussion_comments.where.not(user_id: nil).distinct.pluck(:user_id)
    recipient_ids << discussion.user_id
    recipient_ids << comment.parent.user_id if comment.parent
    recipient_ids = recipient_ids.uniq - [comment.user_id]
    title = I18n.t("notifications.discussion_comment.title", discussion: discussion.title)
    url = Rails.application.routes.url_helpers.discussion_path(discussion, anchor: "comment-#{comment.id}")

    User.where(id: recipient_ids).find_each do |recipient|
      create!(user: recipient, actor: comment.user, notifiable: comment, kind: "discussion_comment",
              title: title, body_excerpt: plain_excerpt(comment.body), url: url)
    end
  end

  def self.notify_followers_of_research_update(update)
    actor = update.user
    slug = actor.public_journey_profile&.slug
    return if slug.blank? || update.research_project.visibility_private_record?

    follower_ids = actor.followers.pluck(:follower_id)
    return if follower_ids.empty?

    title = I18n.t("notifications.followed_research_update.title", name: actor.name)
    url = Rails.application.routes.url_helpers.public_profile_path(slug)

    User.where(id: follower_ids).find_each do |follower|
      existing = find_by(user: follower, actor: actor, kind: "followed_research_update")
      existing ? existing.update!(read_at: nil) : create!(user: follower, actor: actor, notifiable: actor, kind: "followed_research_update", title: title, url: url)
    end
  end

  def self.plain_excerpt(html)
    ActionView::Base.full_sanitizer.sanitize(html.to_s).gsub("&nbsp;", " ").squish.truncate(160)
  end
end
