class AddTestToDelphiParticipants < ActiveRecord::Migration[8.1]
  def change
    add_column :delphi_participants, :test, :boolean, default: false, null: false
  end
end
