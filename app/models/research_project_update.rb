class ResearchProjectUpdate < ApplicationRecord
  belongs_to :research_project, touch: true
  belongs_to :user
  has_many :comments, class_name: "ResearchProjectUpdateComment", dependent: :destroy
  include SafeAttachments

  has_many_attached :attachments
  validates_safe_attachments :attachments, max_size: 15.megabytes

  enum :status, { pending: 0, addressed: 1 }, validate: true

  validates :body, presence: true, length: { maximum: 20_000 }
  validate :body_has_visible_content

  scope :chronological, -> { order(:created_at) }
  scope :prioritized, -> { order(priority: :desc, created_at: :asc) }

  after_create_commit :notify_involved_people

  private

  def body_has_visible_content
    return if body.blank?

    visible_content = ActionView::Base.full_sanitizer.sanitize(body.to_s).gsub("&nbsp;", " ").squish
    errors.add(:body, :blank) if visible_content.blank?
  end

  def notify_involved_people
    begin
      Notification.notify_research_update(self)
    rescue StandardError => e
      Rails.logger.error("ResearchProjectUpdate##{id} in-app notification failed: #{e.message}")
    end

    research_project.notifiable_users(exclude: user).each do |recipient|
      ResearchProjectUpdateMailer.new_update(self, recipient).deliver_now
    rescue StandardError => e
      Rails.logger.error("ResearchProjectUpdate##{id} notify_involved_people to #{recipient.id} failed: #{e.message}")
    end
  end
end
