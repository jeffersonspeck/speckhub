class CreateResearchProjectTimeline < ActiveRecord::Migration[8.1]
  def change
    create_table :research_project_updates do |t|
      t.references :research_project, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :body
      t.integer :status, null: false, default: 0
      t.timestamps
    end

    create_table :research_project_update_comments do |t|
      t.references :research_project_update, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :body
      t.integer :status, null: false, default: 0
      t.timestamps
    end

    add_column :research_projects, :notify_by_email, :boolean, null: false, default: true
    add_column :research_contributors, :notify_by_email, :boolean, null: false, default: true
  end
end
