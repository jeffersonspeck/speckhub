class CreateRadarPins < ActiveRecord::Migration[8.1]
  def change
    create_table :radar_pins do |t|
      t.references :user, null: false, foreign_key: true, index: false
      t.references :company, foreign_key: true
      t.timestamps
    end
    add_index :radar_pins, %i[user_id company_id], unique: true
    add_index :radar_pins, :user_id, unique: true, where: "company_id IS NULL", name: "index_radar_pins_on_user_id_when_personal"
  end
end
