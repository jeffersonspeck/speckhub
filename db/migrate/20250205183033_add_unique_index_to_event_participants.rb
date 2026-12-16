class AddUniqueIndexToEventParticipants < ActiveRecord::Migration[7.2]
  def change
    add_index :event_participants, [:event_id, :document, :document_type], unique: true, name: "index_event_participants_on_event_and_document"    
  end
end
