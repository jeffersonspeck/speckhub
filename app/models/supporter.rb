# A person or organization that supports the platform, shown on the public home.
class Supporter < ApplicationRecord
  LOGO_TYPES = %w[image/png image/jpeg image/webp image/gif].freeze
  LOGO_MAX_SIZE = 5.megabytes

  has_one_attached :logo

  normalizes :name, :url, with: ->(value) { value.strip.presence }

  validates :name, presence: true, length: { maximum: 160 }
  validates :url, length: { maximum: 2_048 }
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :url_is_http
  validate :logo_is_acceptable

  scope :active, -> { where(active: true) }
  scope :ordered, -> { order(:position, :name) }

  def self.next_position
    (maximum(:position) || -1) + 1
  end

  # An upload rejected by the validation is attached but was never stored.
  def logo?
    logo.attached? && logo.blob.persisted?
  end

  private

  def url_is_http
    return if url.blank?

    uri = URI.parse(url)
    errors.add(:url, :invalid) unless uri.is_a?(URI::HTTP) && uri.host.present?
  rescue URI::InvalidURIError
    errors.add(:url, :invalid)
  end

  def logo_is_acceptable
    return unless logo.attached?

    errors.add(:logo, :unsupported_image) unless logo.content_type.in?(LOGO_TYPES)
    errors.add(:logo, :image_too_large) if logo.blob.byte_size > LOGO_MAX_SIZE
  end
end
