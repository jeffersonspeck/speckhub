class CreateCurriculumItemTypes < ActiveRecord::Migration[8.1]
  DEFAULT_TYPES = [
    ["external_certificate", "Certificado externo", 0],
    ["system_certificate", "Certificado do Speck Hub", 1],
    ["event", "Evento", 2],
    ["course", "Curso", 3],
    ["education", "Formação acadêmica", 4],
    ["experience", "Experiência", 5],
    ["award", "Prêmio ou reconhecimento", 6],
    ["publication", "Publicação", 7],
    ["other", "Outro", 8]
  ].freeze

  class MigrationCurriculumItemType < ActiveRecord::Base
    self.table_name = "curriculum_item_types"
  end

  class MigrationCurriculumItem < ActiveRecord::Base
    self.table_name = "curriculum_items"
  end

  def up
    create_table :curriculum_item_types do |t|
      t.string :name, null: false
      t.string :code, null: false
      t.boolean :active, null: false, default: true
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :curriculum_item_types, :code, unique: true
    add_index :curriculum_item_types, %i[active position]

    add_reference :curriculum_items, :curriculum_item_type, foreign_key: true

    MigrationCurriculumItemType.reset_column_information
    MigrationCurriculumItem.reset_column_information
    now = Time.current

    DEFAULT_TYPES.each do |code, name, position|
      type = MigrationCurriculumItemType.create!(
        code: code, name: name, position: position, active: true,
        created_at: now, updated_at: now
      )
      MigrationCurriculumItem.where(kind: position).update_all(curriculum_item_type_id: type.id)
    end

    fallback_id = MigrationCurriculumItemType.find_by!(code: "other").id
    MigrationCurriculumItem.where(curriculum_item_type_id: nil).update_all(curriculum_item_type_id: fallback_id)

    change_column_null :curriculum_items, :curriculum_item_type_id, false
    remove_index :curriculum_items, column: %i[user_id kind]
    remove_column :curriculum_items, :kind, :integer
    add_index :curriculum_items, %i[user_id curriculum_item_type_id], name: "index_curriculum_items_on_user_and_type"
  end

  def down
    add_column :curriculum_items, :kind, :integer, null: false, default: 8
    add_index :curriculum_items, %i[user_id kind]

    MigrationCurriculumItem.reset_column_information
    MigrationCurriculumItemType.reset_column_information
    DEFAULT_TYPES.each do |code, _name, legacy_kind|
      type_id = MigrationCurriculumItemType.find_by(code: code)&.id
      MigrationCurriculumItem.where(curriculum_item_type_id: type_id).update_all(kind: legacy_kind) if type_id
    end

    remove_index :curriculum_items, name: "index_curriculum_items_on_user_and_type"
    remove_reference :curriculum_items, :curriculum_item_type, foreign_key: true
    drop_table :curriculum_item_types
  end
end
