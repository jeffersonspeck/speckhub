class CreateNotifications < ActiveRecord::Migration[8.1]
  def change
    create_table :notifications do |t|
      t.references :user, null: false, foreign_key: true
      t.references :actor, foreign_key: { to_table: :users }
      t.references :notifiable, polymorphic: true
      t.string :kind, null: false
      t.string :title, null: false
      t.string :body_excerpt
      t.string :url, null: false
      t.datetime :read_at
      t.timestamps
    end
    add_index :notifications, %i[user_id read_at]
    add_index :notifications, %i[user_id updated_at]
    add_index :notifications, %i[user_id actor_id kind]
  end
end
