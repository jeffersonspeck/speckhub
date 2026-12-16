class CreateDelphiRounds < ActiveRecord::Migration[8.1]
  def change
    create_table :delphi_rounds do |t|
      t.references :delphi_study, null: false, foreign_key: true
      t.integer :number, null: false
      t.integer :status, null: false, default: 0
      t.text :instructions
      t.datetime :opened_at
      t.datetime :closed_at
      t.boolean :consensus_reached, null: false, default: false
      t.timestamps
    end

    add_index :delphi_rounds, %i[delphi_study_id number], unique: true
  end
end
