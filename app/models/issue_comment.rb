class IssueComment < ApplicationRecord
  belongs_to :issue, counter_cache: true
  belongs_to :user

  has_many_attached :attachments

  validates :body, presence: true, length: { maximum: 10_000 }
  validate :acceptable_attachments

  scope :chronological, -> { order(:created_at) }

  private

  def acceptable_attachments
    attachments.each do |attachment|
      errors.add(:attachments, :too_large) if attachment.blob.byte_size > 15.megabytes
    end
  end
end
