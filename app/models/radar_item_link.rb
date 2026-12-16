class RadarItemLink < ApplicationRecord
  belongs_to :radar_item
  belongs_to :research_project

  validates :research_project_id, uniqueness: { scope: :radar_item_id }
end
