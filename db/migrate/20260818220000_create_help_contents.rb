class CreateHelpContents < ActiveRecord::Migration[8.1]
  def change
    create_table :help_contents do |t|
      t.string :key, null: false
      t.string :locale, null: false
      t.string :title, null: false
      t.boolean :published, null: false, default: true
      t.timestamps
    end
    add_index :help_contents, %i[key locale], unique: true
  end
end
