class CreateDiscussionsAndContentReports < ActiveRecord::Migration[8.1]
  def change
    create_table :discussions do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :body, null: false
      t.boolean :anonymous, null: false, default: false
      t.integer :status, null: false, default: 0
      t.integer :comments_count, null: false, default: 0
      t.timestamps
    end
    add_index :discussions, [:status, :updated_at]

    create_table :discussion_comments do |t|
      t.references :discussion, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.references :parent, foreign_key: { to_table: :discussion_comments }
      t.text :body, null: false
      t.boolean :anonymous, null: false, default: false
      t.boolean :hidden, null: false, default: false
      t.timestamps
    end
    add_index :discussion_comments, [:discussion_id, :created_at]

    create_table :content_reports do |t|
      t.references :reporter, null: false, foreign_key: { to_table: :users }
      t.references :reportable, polymorphic: true, null: false
      t.string :reason, null: false
      t.text :details
      t.text :reported_url
      t.text :content_snapshot
      t.integer :status, null: false, default: 0
      t.references :reviewed_by, foreign_key: { to_table: :users }
      t.datetime :reviewed_at
      t.text :resolution_notes
      t.timestamps
    end
    add_index :content_reports, [:status, :created_at]
  end
end
