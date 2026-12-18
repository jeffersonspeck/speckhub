class RemoveShowRegisteredParticipantNamesFromDelphiStudies < ActiveRecord::Migration[8.1]
  def change
    remove_column :delphi_studies, :show_registered_participant_names, :boolean
  end
end
