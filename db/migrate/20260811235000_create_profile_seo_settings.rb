class CreateProfileSeoSettings < ActiveRecord::Migration[8.1]
  def up
    create_table :profile_seo_settings do |t|
      t.string :site_name, null: false, default: "Speck Hub Educacional"
      t.string :title_template, null: false, default: "%{name} | %{site_name}"
      t.text :description_template, null: false, default: "%{headline} %{bio}"
      t.text :keywords
      t.string :default_image_url
      t.string :google_site_verification
      t.boolean :allow_indexing, null: false, default: true
      t.references :updated_by, foreign_key: { to_table: :users }
      t.timestamps
    end

    execute <<~SQL.squish
      INSERT INTO profile_seo_settings
        (site_name, title_template, description_template, allow_indexing, created_at, updated_at)
      VALUES
        ('Speck Hub Educacional', '%{name} | %{site_name}', '%{headline} %{bio}', TRUE, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP)
    SQL
  end

  def down
    drop_table :profile_seo_settings
  end
end
