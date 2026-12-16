class CreateJourneyFeatures < ActiveRecord::Migration[8.1]
  def change
    create_table :journey_profiles do |t|
      t.references :user, null: false, foreign_key: true, index: { unique: true }
      t.string :slug, null: false
      t.string :headline
      t.text :bio
      t.boolean :public, null: false, default: false
      t.boolean :show_email, null: false, default: false
      t.boolean :show_institutions, null: false, default: true
      t.boolean :show_research, null: false, default: true
      t.boolean :show_curriculum, null: false, default: true
      t.timestamps
    end
    add_index :journey_profiles, :slug, unique: true

    create_table :journey_categories do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.string :color, null: false, default: "#4f46e5"
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :journey_categories, %i[user_id name], unique: true
    add_index :journey_categories, %i[user_id position]

    create_table :research_projects do |t|
      t.references :user, null: false, foreign_key: true
      t.references :journey_category, foreign_key: true
      t.references :company, foreign_key: true
      t.string :title, null: false
      t.text :summary
      t.text :authors
      t.string :journal
      t.string :doi
      t.string :url
      t.integer :status, null: false, default: 0
      t.integer :visibility, null: false, default: 0
      t.integer :priority, null: false, default: 0
      t.date :started_on
      t.date :submitted_on
      t.date :approved_on
      t.date :published_on
      t.timestamps
    end
    add_index :research_projects, %i[user_id status]
    add_index :research_projects, %i[user_id priority]

    create_table :curriculum_items do |t|
      t.references :user, null: false, foreign_key: true
      t.references :journey_category, foreign_key: true
      t.references :company, foreign_key: true
      t.references :event, foreign_key: true
      t.references :certificate, foreign_key: true
      t.references :source_event_participant, foreign_key: { to_table: :event_participants }
      t.string :title, null: false
      t.string :issuer
      t.text :description
      t.integer :kind, null: false, default: 0
      t.integer :visibility, null: false, default: 0
      t.integer :priority, null: false, default: 0
      t.date :started_on
      t.date :ended_on
      t.string :credential_code
      t.string :credential_url
      t.timestamps
    end
    add_index :curriculum_items, %i[user_id kind]
    add_index :curriculum_items, %i[user_id priority]
    add_index :curriculum_items, %i[user_id source_event_participant_id], unique: true,
              where: "source_event_participant_id IS NOT NULL", name: "index_curriculum_items_on_user_and_participant"

    create_table :follows do |t|
      t.references :follower, null: false, foreign_key: { to_table: :users }
      t.references :followable, polymorphic: true, null: false
      t.timestamps
    end
    add_index :follows, %i[follower_id followable_type followable_id], unique: true,
              name: "index_follows_uniqueness"
  end
end
