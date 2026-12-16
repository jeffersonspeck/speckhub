class CreateResearchProjectTypes < ActiveRecord::Migration[8.1]
  class MigrationProjectType < ActiveRecord::Base
    self.table_name = "research_project_types"
  end

  class MigrationPortfolio < ActiveRecord::Base
    self.table_name = "research_portfolios"
  end

  DEFAULT_TYPES = [
    { name: "Pesquisa", code: "research", position: 0 },
    { name: "Graduação", code: "undergraduate", position: 1 },
    { name: "Pós-graduação", code: "postgraduate", position: 2 }
  ].freeze

  def up
    create_table :research_project_types do |t|
      t.string :name, null: false
      t.string :code, null: false
      t.integer :position, null: false, default: 0
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :research_project_types, "LOWER(name)", unique: true, name: "index_research_project_types_on_lower_name"
    add_index :research_project_types, :code, unique: true

    DEFAULT_TYPES.each { |attributes| MigrationProjectType.create!(attributes.merge(active: true)) }
    research_type = MigrationProjectType.find_by!(code: "research")

    add_reference :research_portfolios, :research_project_type, foreign_key: true
    MigrationPortfolio.update_all(research_project_type_id: research_type.id)
    change_column_null :research_portfolios, :research_project_type_id, false
  end

  def down
    remove_reference :research_portfolios, :research_project_type, foreign_key: true
    drop_table :research_project_types
  end
end
