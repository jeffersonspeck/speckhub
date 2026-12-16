class CreateDelphiStatements < ActiveRecord::Migration[8.1]
  def change
    create_table :delphi_statements do |t|
      t.references :delphi_round, null: false, foreign_key: true
      t.references :previous_statement, foreign_key: { to_table: :delphi_statements }
      t.text :body, null: false
      t.integer :position, null: false, default: 0
      t.integer :origin, null: false, default: 0
      t.float :mean_score
      t.float :median_score
      t.float :std_dev
      t.float :iqr
      t.float :percent_agreement
      t.boolean :consensus_reached, null: false, default: false
      t.timestamps
    end
  end
end
