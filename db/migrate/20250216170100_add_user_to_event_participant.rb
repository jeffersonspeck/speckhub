class AddUserToEventParticipant < ActiveRecord::Migration[7.2]
  def change
    add_reference :event_participants, :user, null: false, foreign_key: true
  end
end
