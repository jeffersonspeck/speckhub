class NullifyDelphiStatementPreviousStatementFk < ActiveRecord::Migration[8.1]
  def change
    remove_foreign_key :delphi_statements, column: :previous_statement_id
    add_foreign_key :delphi_statements, :delphi_statements, column: :previous_statement_id, on_delete: :nullify
  end
end
