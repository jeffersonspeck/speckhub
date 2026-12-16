class AddViewsCountToPublicPages < ActiveRecord::Migration[8.1]
  def change
    add_column :journey_profiles, :views_count, :integer, null: false, default: 0
    add_column :research_projects, :views_count, :integer, null: false, default: 0
    add_column :companies, :views_count, :integer, null: false, default: 0
  end
end
