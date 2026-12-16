class CreateCertificates < ActiveRecord::Migration[7.2]
  def change
    create_table :certificates do |t|
      t.references :event, null: false, foreign_key: true
      t.references :certificate_template, null: false, foreign_key: true
      t.datetime :issued_at

      t.timestamps
    end
  end
end
