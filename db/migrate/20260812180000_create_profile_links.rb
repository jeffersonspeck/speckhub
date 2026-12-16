class CreateProfileLinks < ActiveRecord::Migration[7.1]
  DEFAULT_TYPES = [
    { name: "Currículo Lattes", code: "lattes", icon_class: "fas fa-id-card", placeholder: "https://lattes.cnpq.br/0000000000000000", position: 0 },
    { name: "ORCID", code: "orcid", icon_class: "fab fa-orcid", placeholder: "https://orcid.org/0000-0000-0000-0000", position: 1 },
    { name: "Google Acadêmico", code: "google_scholar", icon_class: "fas fa-graduation-cap", placeholder: "https://scholar.google.com/citations?user=...", position: 2 },
    { name: "ResearchGate", code: "researchgate", icon_class: "fab fa-researchgate", placeholder: "https://www.researchgate.net/profile/...", position: 3 },
    { name: "Scopus", code: "scopus", icon_class: "fas fa-book-open", placeholder: "https://www.scopus.com/authid/detail.uri?authorId=...", position: 4 },
    { name: "Web of Science", code: "web_of_science", icon_class: "fas fa-globe", placeholder: "https://www.webofscience.com/wos/author/record/...", position: 5 },
    { name: "LinkedIn", code: "linkedin", icon_class: "fab fa-linkedin", placeholder: "https://www.linkedin.com/in/...", position: 6 },
    { name: "GitHub", code: "github", icon_class: "fab fa-github", placeholder: "https://github.com/...", position: 7 },
    { name: "Site pessoal", code: "website", icon_class: "fas fa-link", placeholder: "https://...", position: 8 }
  ].freeze

  def up
    create_table :profile_link_types do |t|
      t.string :name, null: false
      t.string :code, null: false
      t.string :icon_class
      t.string :placeholder
      t.integer :position, null: false, default: 0
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :profile_link_types, :name, unique: true
    add_index :profile_link_types, :code, unique: true
    add_index :profile_link_types, %i[active position]

    create_table :journey_profile_links do |t|
      t.references :journey_profile, null: false, foreign_key: true
      t.references :profile_link_type, null: false, foreign_key: true
      t.string :label
      t.string :url, null: false, limit: 2_048
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :journey_profile_links, %i[journey_profile_id profile_link_type_id],
              unique: true, name: "index_profile_links_on_profile_and_type"

    add_column :journey_profiles, :show_links, :boolean, null: false, default: true

    now = Time.current
    rows = DEFAULT_TYPES.map { |attributes| attributes.merge(active: true, created_at: now, updated_at: now) }
    ProfileLinkTypeForMigration.insert_all!(rows)
  end

  def down
    remove_column :journey_profiles, :show_links
    drop_table :journey_profile_links
    drop_table :profile_link_types
  end

  class ProfileLinkTypeForMigration < ActiveRecord::Base
    self.table_name = "profile_link_types"
  end
end
