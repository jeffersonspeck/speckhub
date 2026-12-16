class CreateCurriculumItemMembers < ActiveRecord::Migration[8.1]
  def change
    create_table :curriculum_item_members do |t|
      t.references :curriculum_item, null: false, foreign_key: true
      t.references :user, foreign_key: true
      t.references :company, foreign_key: true
      t.string :name, null: false, limit: 160
      t.string :role, limit: 120
      t.integer :position, null: false, default: 0
      t.timestamps
    end
  end
end
