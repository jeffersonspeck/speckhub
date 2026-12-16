class AddShowRegisteredParticipantNamesToDelphiStudies < ActiveRecord::Migration[8.1]
  def change
    add_column :delphi_studies, :show_registered_participant_names, :boolean, default: false, null: false
  end
end
