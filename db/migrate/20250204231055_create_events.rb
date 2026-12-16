class CreateEvents < ActiveRecord::Migration[7.2]
  def change
    create_table :events do |t|
      t.references :company, null: false, foreign_key: true
      t.string :name
      t.text :description
      t.datetime :start_date
      t.datetime :end_date
      t.string :venue_name
      t.string :zip_code
      t.string :address
      t.string :address_number
      t.string :address_obs
      t.string :neighborhood
      t.string :city
      t.string :city_code
      t.string :province
      t.string :country
      t.string :contact_email
      t.string :contact_phone
      t.boolean :is_online
      t.string :online_link
      t.integer :created_by

      t.timestamps
    end
  end
end
