class CreateOperationalManagement < ActiveRecord::Migration[8.1]
  def change
    create_table :vehicles do |t|
      t.references :company, null: false, foreign_key: true
      t.references :owner, foreign_key: { to_table: :users }
      t.references :driver, foreign_key: { to_table: :users }
      t.string :plate, null: false
      t.string :renavam
      t.string :chassis
      t.string :make, null: false
      t.string :model, null: false
      t.integer :year
      t.string :category, null: false
      t.integer :operational_status, null: false, default: 0
      t.text :notes
      t.timestamps
    end

    add_index :vehicles, %i[company_id plate], unique: true
    add_index :vehicles, %i[company_id renavam], unique: true, where: "renavam IS NOT NULL"
    add_index :vehicles, %i[company_id chassis], unique: true, where: "chassis IS NOT NULL"
    add_index :vehicles, %i[company_id operational_status]

    create_table :issues do |t|
      t.references :company, null: false, foreign_key: true
      t.references :vehicle, foreign_key: true
      t.references :responsible, foreign_key: { to_table: :users }
      t.references :created_by, null: false, foreign_key: { to_table: :users }
      t.string :title, null: false
      t.text :description, null: false
      t.integer :issue_type, null: false, default: 0
      t.integer :status, null: false, default: 0
      t.integer :priority, null: false, default: 1
      t.date :due_on
      t.integer :issue_comments_count, null: false, default: 0
      t.timestamps
    end

    add_index :issues, %i[company_id status updated_at]
    add_index :issues, %i[company_id due_on]
    add_index :issues, %i[company_id priority]

    create_table :issue_comments do |t|
      t.references :issue, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :body, null: false
      t.timestamps
    end

    add_index :issue_comments, %i[issue_id created_at]
  end
end
