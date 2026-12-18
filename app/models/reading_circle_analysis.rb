class ReadingCircleAnalysis < ApplicationRecord
  include SafeAttachments

  belongs_to :reading_circle_participant

  has_many_attached :attachments
  validates_safe_attachments :attachments, max_size: 15.megabytes

  validates :body, length: { maximum: 50_000 }
  validate :body_or_attachment_present

  delegate :reading_circle, to: :reading_circle_participant

  def visible_body?
    ActionView::Base.full_sanitizer.sanitize(body.to_s).gsub("&nbsp;", " ").squish.present?
  end

  private

  def body_or_attachment_present
    errors.add(:body, :blank) unless visible_body? || attachments.attached?
  end
end
