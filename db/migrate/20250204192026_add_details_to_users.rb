class AddDetailsToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :address, :string
    add_column :users, :phone, :string
    add_column :users, :city, :string
    add_column :users, :city_code, :string
    add_column :users, :zip_code, :string
    add_column :users, :province, :string
    add_column :users, :country, :string
  end
end
