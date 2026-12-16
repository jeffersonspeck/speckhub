class CreateLinks < ActiveRecord::Migration[7.2]
  def change
    create_table :links do |t|
      t.string :original_url
      t.boolean :use_redirect
      t.string :token
      t.integer :created_by     

      t.timestamps
    end
  end
end
