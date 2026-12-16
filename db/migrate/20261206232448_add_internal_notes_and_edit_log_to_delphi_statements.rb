class AddInternalNotesAndEditLogToDelphiStatements < ActiveRecord::Migration[8.1]
  def change
    add_column :delphi_statements, :internal_notes, :text

    create_table :delphi_statement_edits do |t|
      t.references :delphi_statement, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.text :previous_body
      t.text :new_body
      t.text :previous_internal_notes
      t.text :new_internal_notes

      t.timestamps
    end
  end
end
