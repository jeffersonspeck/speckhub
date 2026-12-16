class CreateResearchInstitutions < ActiveRecord::Migration[8.1]
  class MigrationResearchProject < ActiveRecord::Base
    self.table_name = "research_projects"
  end

  class MigrationResearchInstitution < ActiveRecord::Base
    self.table_name = "research_institutions"
  end

  def up
    create_table :research_institutions do |t|
      t.references :contributable, polymorphic: true, null: false
      t.references :company, null: false, foreign_key: true
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :research_institutions,
              %i[contributable_type contributable_id company_id],
              unique: true,
              name: "idx_unique_research_institution"

    MigrationResearchProject.reset_column_information
    MigrationResearchInstitution.reset_column_information

    MigrationResearchProject.where.not(company_id: nil).find_each do |project|
      MigrationResearchInstitution.create!(
        contributable_type: "ResearchProject",
        contributable_id: project.id,
        company_id: project.company_id,
        position: 0,
        created_at: Time.current,
        updated_at: Time.current
      )
    end

    remove_foreign_key :research_projects, :companies
    remove_index :research_projects, :company_id
    remove_column :research_projects, :company_id, :bigint
  end

  def down
    add_column :research_projects, :company_id, :bigint
    add_index :research_projects, :company_id, name: "index_research_projects_on_company_id"
    add_foreign_key :research_projects, :companies

    MigrationResearchProject.reset_column_information
    MigrationResearchInstitution.reset_column_information

    MigrationResearchInstitution.where(contributable_type: "ResearchProject").order(:position, :id).each do |institution|
      MigrationResearchProject.where(id: institution.contributable_id, company_id: nil)
        .update_all(company_id: institution.company_id)
    end

    drop_table :research_institutions
  end
end
