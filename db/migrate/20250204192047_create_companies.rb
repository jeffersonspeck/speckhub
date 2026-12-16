class CreateCompanies < ActiveRecord::Migration[7.2]
  def change
    create_table :companies do |t|
      t.string :name
      t.string :email
      t.string :phone
      t.string :address
      t.string :city
      t.string :city_code
      t.string :zip_code
      t.string :province
      t.string :country
      t.string :website
      t.integer :created_by

      t.timestamps
    end
  end
end
