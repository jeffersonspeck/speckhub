class AddNeighborhoodToCompany < ActiveRecord::Migration[7.2]
  def change
    add_column :companies, :neighborhood, :string
  end
end
