# An image placed in the text of an editor. The text keeps only the link to the file.
class EditorImage < ApplicationRecord
  CONTENT_TYPES = %w[image/png image/jpeg image/webp image/gif].freeze
  MAX_SIZE = 10.megabytes

  belongs_to :user, optional: true
  has_one_attached :file

  validate :file_is_acceptable

  def self.acceptable?(content_type, byte_size)
    content_type.to_s.in?(CONTENT_TYPES) && byte_size.to_i.positive? && byte_size.to_i <= MAX_SIZE
  end

  def path
    Rails.application.routes.url_helpers.rails_blob_path(file, disposition: "inline", only_path: true)
  end

  private

  def file_is_acceptable
    return errors.add(:file, :blank) unless file.attached?

    errors.add(:file, :invalid) unless self.class.acceptable?(file.blob.content_type, file.blob.byte_size)
  end
end
