class AddTitleToDelphiRoundsAndDelphiStatements < ActiveRecord::Migration[8.1]
  def change
    add_column :delphi_rounds, :title, :string
    add_column :delphi_statements, :title, :string
  end
end
