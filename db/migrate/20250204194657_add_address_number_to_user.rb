class AddAddressNumberToUser < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :address_number, :string
    add_column :users, :address_obs, :string
  end
end
