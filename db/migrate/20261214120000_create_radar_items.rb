class CreateRadarItems < ActiveRecord::Migration[8.1]
  def change
    create_table :radar_items do |t|
      t.references :user, null: false, foreign_key: true
      t.integer :kind, null: false, default: 0
      t.string :name, null: false
      t.string :impact
      t.string :url
      t.string :submission_url
      t.string :template_url
      t.date :submission_on
      t.date :notification_on
      t.date :starts_on
      t.date :ends_on
      t.text :notes

      t.timestamps
    end

    create_table :radar_item_links do |t|
      t.references :radar_item, null: false, foreign_key: true, index: false
      t.references :research_project, null: false, foreign_key: true

      t.timestamps
    end
    add_index :radar_item_links, %i[radar_item_id research_project_id], unique: true
  end
end
