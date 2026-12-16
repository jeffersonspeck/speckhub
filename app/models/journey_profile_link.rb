class JourneyProfileLink < ApplicationRecord
  belongs_to :journey_profile
  belongs_to :profile_link_type

  # Set on links that were found written in the biography; on save their address is taken out of it.
  attr_accessor :from_bio

  before_validation :normalize_url

  validates :profile_link_type_id, uniqueness: { scope: :journey_profile_id }
  validates :label, length: { maximum: 100 }
  validates :url, presence: true, length: { maximum: 2_048 }, format: URI::DEFAULT_PARSER.make_regexp(%w[http https])
  validates :position, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :profile_link_type_must_be_active, on: :create

  scope :ordered, -> { joins(:profile_link_type).order(:position, "profile_link_types.position", "profile_link_types.name") }

  private

  def normalize_url
    value = url.to_s.strip
    self.url = value.match?(/\Ahttps?:\/\//i) || value.blank? ? value : "https://#{value}"
  end

  def profile_link_type_must_be_active
    return if profile_link_type&.active?

    errors.add(:profile_link_type, :inactive)
  end
end
