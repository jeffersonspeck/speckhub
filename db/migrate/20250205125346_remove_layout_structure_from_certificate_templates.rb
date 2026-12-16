class RemoveLayoutStructureFromCertificateTemplates < ActiveRecord::Migration[7.2]
  def change
    remove_column :certificate_templates, :layout_structure, :string
  end
end
