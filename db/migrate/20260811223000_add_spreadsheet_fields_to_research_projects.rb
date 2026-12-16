class AddSpreadsheetFieldsToResearchProjects < ActiveRecord::Migration[8.1]
  def change
    change_table :research_projects, bulk: true do |t|
      t.boolean :published_social_media, null: false, default: false
      t.text :citation
      t.string :submission_owner
      t.text :coauthors
      t.string :research_type
      t.string :event_name
      t.string :event_url
      t.date :event_on
      t.text :notes
    end
  end
end
