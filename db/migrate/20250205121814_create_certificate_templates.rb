class CreateCertificateTemplates < ActiveRecord::Migration[7.2]
  def change
    create_table :certificate_templates do |t|
      t.references :company, foreign_key: true, null: true # Pode ser de uma empresa
      t.references :user, foreign_key: true, null: true    # Ou de um usuário
      t.string :name, null: false
      t.text :description
      t.string :background_image
      t.text :layout_structure, null: false # JSON ou HTML para estrutura do certificado
      t.boolean :is_public, default: false # Se for público, pode ser usado por qualquer evento
      t.integer :created_by, null: false

      t.timestamps
    end
  end
end
