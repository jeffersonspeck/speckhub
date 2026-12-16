class AddMasterGovernance < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :active, :boolean, default: true, null: false
    add_column :companies, :active, :boolean, default: true, null: false

    create_table :platform_rules do |t|
      t.string :key, null: false
      t.string :name, null: false
      t.text :description
      t.string :value, null: false
      t.string :value_type, null: false, default: "boolean"
      t.boolean :active, null: false, default: true
      t.references :updated_by, foreign_key: { to_table: :users }
      t.timestamps
    end

    add_index :platform_rules, :key, unique: true
  end
end
