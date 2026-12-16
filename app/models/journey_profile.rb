class JourneyProfile < ApplicationRecord
  include Sluggable

  belongs_to :user
  has_many :profile_links, -> { ordered }, class_name: "JourneyProfileLink", dependent: :destroy, inverse_of: :journey_profile

  accepts_nested_attributes_for :profile_links, allow_destroy: true, reject_if: :all_blank

  validates :research_areas, length: { maximum: 500 }, allow_blank: true

  # Research areas are typed separated by commas or semicolons.
  def research_area_list
    research_areas.to_s.split(/[,;]/).map(&:strip).reject(&:blank?).uniq
  end

  private

  def slug_source
    user&.name.presence || user&.email.to_s.split("@").first || "perfil"
  end
end
