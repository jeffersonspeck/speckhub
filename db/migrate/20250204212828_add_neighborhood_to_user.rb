class AddNeighborhoodToUser < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :neighborhood, :string
  end
end
