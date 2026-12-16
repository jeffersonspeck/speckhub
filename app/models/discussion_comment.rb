class DiscussionComment < ApplicationRecord
  belongs_to :discussion, counter_cache: :comments_count, touch: true
  belongs_to :user
  belongs_to :parent, class_name: "DiscussionComment", optional: true
  has_many :replies, class_name: "DiscussionComment", foreign_key: :parent_id, dependent: :destroy, inverse_of: :parent
  include SafeAttachments

  has_many_attached :attachments
  validates_safe_attachments :attachments, max_size: 15.megabytes

  validates :body, presence: true, length: { maximum: 10_000 }
  validate :parent_belongs_to_discussion
  validate :body_has_visible_content

  after_create_commit :notify_involved_people

  scope :roots, -> { where(parent_id: nil) }
  scope :visible, -> { where(hidden: false) }
  scope :chronological, -> { order(:created_at) }

  def author_visible_to?(viewer)
    !anonymous? || viewer&.admin? || viewer&.master?
  end

  private

  def notify_involved_people
    Notification.notify_discussion_comment(self)
  rescue StandardError => e
    Rails.logger.error("DiscussionComment##{id} notify_involved_people failed: #{e.message}")
  end

  def parent_belongs_to_discussion
    return if parent.blank? || parent.discussion_id == discussion_id

    errors.add(:parent, :invalid)
  end

  def body_has_visible_content
    return if body.blank?

    visible_content = ActionView::Base.full_sanitizer.sanitize(body.to_s).gsub("&nbsp;", " ").squish
    errors.add(:body, :blank) if visible_content.blank?
  end

end
