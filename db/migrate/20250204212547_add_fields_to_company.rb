class AddFieldsToCompany < ActiveRecord::Migration[7.2]
  def change
    add_column :companies, :address_number, :string
    add_column :companies, :address_obs, :string
  end
end
