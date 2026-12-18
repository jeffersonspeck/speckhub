# A Lattes CV read once and kept while the person decides, item by item, what goes where.
class CreateLattesImports < ActiveRecord::Migration[8.1]
  NEW_CURRICULUM_TYPES = [
    { code: "examining_board", name: "Participação em banca", position: 9 },
    { code: "supervision", name: "Orientação", position: 10 }
  ].freeze

  def up
    create_table :lattes_imports do |t|
      t.references :user, null: false, foreign_key: true
      t.string :lattes_id, null: false, limit: 16
      t.string :person_name
      t.date :lattes_updated_on
      t.jsonb :entries, null: false, default: []
      t.datetime :fetched_at
      t.datetime :imported_at
      t.timestamps
    end
    add_index :lattes_imports, %i[user_id lattes_id], unique: true

    NEW_CURRICULUM_TYPES.each do |type|
      execute <<~SQL.squish
        INSERT INTO curriculum_item_types (code, name, position, active, created_at, updated_at)
        SELECT #{quote(type[:code])}, #{quote(type[:name])}, #{type[:position]}, TRUE, NOW(), NOW()
        WHERE NOT EXISTS (SELECT 1 FROM curriculum_item_types WHERE code = #{quote(type[:code])} OR LOWER(name) = LOWER(#{quote(type[:name])}))
      SQL
    end
  end

  def down
    drop_table :lattes_imports
  end

  private

  def quote(value)
    connection.quote(value)
  end
end
