class AddDocumentPrivacyToCurriculumItems < ActiveRecord::Migration[8.1]
  def change
    add_column :curriculum_items, :document_public, :boolean, default: false, null: false
    add_column :curriculum_items, :document_note, :string, limit: 500
  end
end
