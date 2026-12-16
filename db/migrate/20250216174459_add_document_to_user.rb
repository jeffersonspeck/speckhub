class AddDocumentToUser < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :document, :string
    add_column :users, :document_type, :string
  end
end
