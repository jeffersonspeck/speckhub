class AddDocumentToCompany < ActiveRecord::Migration[7.2]
  def change
    add_column :companies, :document, :string
    add_column :companies, :document_type, :string
  end
end
