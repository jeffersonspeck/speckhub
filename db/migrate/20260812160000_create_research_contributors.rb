class CreateResearchContributors < ActiveRecord::Migration[8.1]
  def change
    create_table :research_contributors do |t|
      t.references :contributable, polymorphic: true, null: false
      t.references :user, foreign_key: true
      t.string :name, null: false
      t.string :email
      t.string :affiliation
      t.string :contribution_role
      t.string :orcid
      t.integer :position, null: false, default: 0
      t.timestamps
    end

    add_index :research_contributors,
              %i[contributable_type contributable_id user_id],
              unique: true,
              where: "user_id IS NOT NULL",
              name: "idx_unique_registered_research_contributor"
  end
end
