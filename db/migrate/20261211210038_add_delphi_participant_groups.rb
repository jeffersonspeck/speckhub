class AddDelphiParticipantGroups < ActiveRecord::Migration[8.1]
  def change
    create_table :delphi_participant_groups do |t|
      t.references :delphi_study, null: false, foreign_key: true
      t.string :name, null: false

      t.timestamps
    end

    add_reference :delphi_participants, :delphi_participant_group, foreign_key: true, null: true
  end
end
