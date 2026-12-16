class AddIndividualSubscribeToEvent < ActiveRecord::Migration[7.2]
  def change
    add_column :events, :individual_subscribe, :boolean, default: true
  end
end
