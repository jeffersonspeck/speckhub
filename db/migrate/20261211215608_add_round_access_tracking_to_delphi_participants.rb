class AddRoundAccessTrackingToDelphiParticipants < ActiveRecord::Migration[8.1]
  def change
    add_column :delphi_participants, :round_access_count, :integer, default: 0, null: false
    add_reference :delphi_participants, :last_accessed_round, null: true, foreign_key: { to_table: :delphi_rounds }
  end
end
