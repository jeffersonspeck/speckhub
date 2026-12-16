class CreateResearchPortfolios < ActiveRecord::Migration[8.1]
  def change
    create_table :research_portfolios do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.text :description
      t.integer :status, null: false, default: 0
      t.date :started_on
      t.date :ended_on
      t.timestamps
    end

    add_index :research_portfolios, %i[user_id name], unique: true
    add_reference :research_projects, :research_portfolio, foreign_key: true
  end
end
