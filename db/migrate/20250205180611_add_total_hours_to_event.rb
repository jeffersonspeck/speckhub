class AddTotalHoursToEvent < ActiveRecord::Migration[7.2]
  def change
    add_column :events, :total_hours, :decimal
  end
end
