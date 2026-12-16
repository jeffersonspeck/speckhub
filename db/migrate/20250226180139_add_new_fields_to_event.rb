class AddNewFieldsToEvent < ActiveRecord::Migration[7.2]
  def change
    add_column :events, :published, :boolean, default: false
    add_column :events, :finished, :boolean, default: false
  end
end
