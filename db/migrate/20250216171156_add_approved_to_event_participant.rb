class AddApprovedToEventParticipant < ActiveRecord::Migration[7.2]
  def change
    add_column :event_participants, :approved, :boolean, default: false
  end
end
