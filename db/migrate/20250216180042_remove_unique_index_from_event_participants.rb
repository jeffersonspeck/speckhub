class RemoveUniqueIndexFromEventParticipants < ActiveRecord::Migration[7.2]
  def change
    remove_index :event_participants, name: "index_event_participants_on_event_and_document"    
  end
end
