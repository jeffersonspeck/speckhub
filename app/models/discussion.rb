class Discussion < ApplicationRecord
  belongs_to :user
  has_many :discussion_comments, dependent: :destroy
  include SafeAttachments

  has_many_attached :attachments
  validates_safe_attachments :attachments, max_size: 15.megabytes

  enum :status, { open: 0, closed: 1, hidden: 2 }, validate: true

  validates :title, presence: true, length: { maximum: 180 }
  validates :body, presence: true, length: { maximum: 20_000 }

  validate :body_has_visible_content
  scope :visible_to_community, -> { where.not(status: :hidden) }
  scope :recent, -> { order(updated_at: :desc) }

  def author_visible_to?(viewer)
    !anonymous? || viewer&.admin? || viewer&.master?
  end

  private

  def body_has_visible_content
    return if body.blank?

    visible_content = ActionView::Base.full_sanitizer.sanitize(body.to_s).gsub("&nbsp;", " ").squish
    errors.add(:body, :blank) if visible_content.blank?
  end
end
