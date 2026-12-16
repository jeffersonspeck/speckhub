class CreateEventParticipants < ActiveRecord::Migration[7.2]
  def change
    create_table :event_participants do |t|
      t.references :event, null: false, foreign_key: true
      t.string :name
      t.string :document
      t.string :document_type
      t.string :phone
      t.string :email

      t.timestamps
    end
  end
end
