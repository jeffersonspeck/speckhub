class CreateAboutContents < ActiveRecord::Migration[8.1]
  def change
    create_table :about_contents do |t|
      t.string :locale, null: false
      t.string :title, null: false
      t.timestamps
    end
    add_index :about_contents, :locale, unique: true
  end
end
