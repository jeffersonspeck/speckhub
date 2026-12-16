class AddSpeakerToEvent < ActiveRecord::Migration[7.2]
  def change
    add_column :events, :speaker, :string
  end
end
