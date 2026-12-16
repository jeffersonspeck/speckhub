class CreateContributorRoles < ActiveRecord::Migration[8.1]
  class MigrationContributorRole < ActiveRecord::Base
    self.table_name = "contributor_roles"
  end

  class MigrationResearchContributor < ActiveRecord::Base
    self.table_name = "research_contributors"
  end

  DEFAULT_ROLES = [
    { name: "Autor", code: "author" },
    { name: "Coautor", code: "coauthor" },
    { name: "Orientador", code: "advisor" },
    { name: "Coorientador", code: "co_advisor" },
    { name: "Participante", code: "participant" },
    { name: "Colaborador", code: "collaborator" }
  ].freeze

  def up
    create_table :contributor_roles do |t|
      t.string :name, null: false
      t.string :code, null: false
      t.integer :position, null: false, default: 0
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :contributor_roles, "LOWER(name)", unique: true, name: "index_contributor_roles_on_lower_name"
    add_index :contributor_roles, :code, unique: true

    DEFAULT_ROLES.each_with_index { |attributes, index| MigrationContributorRole.create!(attributes.merge(position: index, active: true)) }
    author_role = MigrationContributorRole.find_by!(code: "author")

    add_reference :research_contributors, :contributor_role, foreign_key: true

    MigrationContributorRole.reset_column_information
    MigrationResearchContributor.reset_column_information

    MigrationResearchContributor.find_each do |contributor|
      value = contributor.contribution_role.to_s.strip
      role = if value.blank?
        author_role
      else
        MigrationContributorRole.find_by("LOWER(name) = ?", value.downcase) || MigrationContributorRole.create!(
          name: value,
          code: generate_code(value),
          position: MigrationContributorRole.maximum(:position).to_i + 1
        )
      end
      contributor.update_columns(contributor_role_id: role.id)
    end

    change_column_null :research_contributors, :contributor_role_id, false
    remove_column :research_contributors, :contribution_role, :string
  end

  def down
    add_column :research_contributors, :contribution_role, :string
    MigrationResearchContributor.reset_column_information
    MigrationContributorRole.reset_column_information

    MigrationResearchContributor.find_each do |contributor|
      role = MigrationContributorRole.find_by(id: contributor.contributor_role_id)
      contributor.update_columns(contribution_role: role&.name)
    end

    remove_reference :research_contributors, :contributor_role, foreign_key: true
    drop_table :contributor_roles
  end

  private

  def generate_code(name)
    base = name.to_s.parameterize(separator: "_").presence || "funcao"
    candidate = base
    suffix = 2
    while MigrationContributorRole.exists?(code: candidate)
      candidate = "#{base}_#{suffix}"
      suffix += 1
    end
    candidate
  end
end
