class CreateMessages < ActiveRecord::Migration[8.1]
  def change
    create_table :messages do |t|
      t.references :sender, null: false, foreign_key: { to_table: :users }
      t.references :recipient, null: false, foreign_key: { to_table: :users }
      t.text :body, null: false
      t.datetime :read_at
      t.timestamps
    end
    add_index :messages, %i[recipient_id read_at]
    add_index :messages, %i[recipient_id created_at]
    add_index :messages, %i[sender_id created_at]
  end
end
