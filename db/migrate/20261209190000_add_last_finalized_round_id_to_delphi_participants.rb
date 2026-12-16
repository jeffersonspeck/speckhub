class AddLastFinalizedRoundIdToDelphiParticipants < ActiveRecord::Migration[8.1]
  def change
    add_reference :delphi_participants, :last_finalized_round, foreign_key: { to_table: :delphi_rounds }, null: true
  end
end
