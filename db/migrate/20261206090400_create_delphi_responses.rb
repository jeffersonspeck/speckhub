class CreateDelphiResponses < ActiveRecord::Migration[8.1]
  def change
    create_table :delphi_responses do |t|
      t.references :delphi_statement, null: false, foreign_key: true
      t.references :delphi_participant, null: false, foreign_key: true
      t.integer :score
      t.text :comment
      t.datetime :submitted_at
      t.timestamps
    end

    add_index :delphi_responses, %i[delphi_statement_id delphi_participant_id], unique: true, name: "index_delphi_responses_on_statement_and_participant"
  end
end
