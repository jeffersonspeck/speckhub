class CreateEventEvents < ActiveRecord::Migration[7.2]
  def change
    create_table :event_events do |t|
      t.references :event, null: false, foreign_key: { to_table: :events }
      t.references :sub_event, null: false, foreign_key: { to_table: :events }
      t.timestamps
    end
  end
end

