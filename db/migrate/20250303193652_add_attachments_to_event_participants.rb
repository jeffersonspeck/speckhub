class AddAttachmentsToEventParticipants < ActiveRecord::Migration[7.2]
  def change
    add_column :event_participants, :attachments, :json, default: []
  end
end
