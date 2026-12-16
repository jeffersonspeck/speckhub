class AddResearchAreasToJourneyProfiles < ActiveRecord::Migration[8.1]
  def change
    add_column :journey_profiles, :research_areas, :string, limit: 500
  end
end
