class CreateCertificateElements < ActiveRecord::Migration[7.2]
  def change
    create_table :certificate_elements do |t|
      t.string :code, null: false
      t.string :name, null: false
      t.text :description
      t.boolean :active, default: true
      t.boolean :is_textual, default: true
      t.text :example_text

      t.timestamps
    end
  end
end
