class AddLayoutStructureToCertificateTemplate < ActiveRecord::Migration[7.2]
  def change
    add_column :certificate_templates, :layout_structure, :jsonb, default: {}
  end
end
