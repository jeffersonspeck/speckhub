# Someone's choice to see a radar in miniature on their dashboard: the one of an
# institution or, without a company, their own.
class RadarPin < ApplicationRecord
  belongs_to :user
  belongs_to :company, optional: true

  validates :company_id, uniqueness: { scope: :user_id }

  # Access to the institution's radar may have been lost since it was chosen.
  def self.visible_for(user)
    includes(:company).where(user_id: user.id).select { |pin| pin.visible? }
      .sort_by { |pin| pin.company ? [ 1, pin.company.name.downcase ] : [ 0, "" ] }
  end

  def visible?
    company ? user.company_permission?(company, "radar", :list) : !user.master?
  end

  def radar
    @radar ||= RadarLayout.new((company ? company.radar_items : RadarItem.on_radar_of(user)).for_listing)
  end
end
