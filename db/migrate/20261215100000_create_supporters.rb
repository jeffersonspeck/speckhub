class CreateSupporters < ActiveRecord::Migration[8.1]
  def change
    create_table :supporters do |t|
      t.string :name, null: false
      t.string :url, limit: 2_048
      t.integer :position, null: false, default: 0
      t.boolean :active, null: false, default: true
      t.timestamps
    end
    add_index :supporters, %i[active position]
  end
end
