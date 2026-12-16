class ResearchProjectUpdateComment < ApplicationRecord
  belongs_to :research_project_update, touch: true
  belongs_to :user
  include SafeAttachments

  has_many_attached :attachments
  validates_safe_attachments :attachments, max_size: 15.megabytes

  enum :status, { pending: 0, addressed: 1 }, validate: true

  validates :body, presence: true, length: { maximum: 10_000 }
  validate :body_has_visible_content

  scope :chronological, -> { order(:created_at) }

  after_create_commit :notify_involved_people

  private

  def body_has_visible_content
    return if body.blank?

    visible_content = ActionView::Base.full_sanitizer.sanitize(body.to_s).gsub("&nbsp;", " ").squish
    errors.add(:body, :blank) if visible_content.blank?
  end

  def notify_involved_people
    begin
      Notification.notify_research_comment(self)
    rescue StandardError => e
      Rails.logger.error("ResearchProjectUpdateComment##{id} in-app notification failed: #{e.message}")
    end

    research_project = research_project_update.research_project
    research_project.notifiable_users(exclude: user).each do |recipient|
      ResearchProjectUpdateMailer.new_comment(self, recipient).deliver_now
    rescue StandardError => e
      Rails.logger.error("ResearchProjectUpdateComment##{id} notify_involved_people to #{recipient.id} failed: #{e.message}")
    end
  end
end
