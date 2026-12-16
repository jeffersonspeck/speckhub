class CreateNavigationFavorites < ActiveRecord::Migration[8.1]
  def change
    create_table :navigation_favorites do |t|
      t.references :user, null: false, foreign_key: true
      t.string :key, null: false
      t.timestamps
    end

    add_index :navigation_favorites, %i[user_id key], unique: true
  end
end
