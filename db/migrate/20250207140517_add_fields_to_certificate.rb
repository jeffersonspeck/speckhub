class AddFieldsToCertificate < ActiveRecord::Migration[7.2]
  def change
    add_column :certificates, :certificate_subtitle, :string
    add_column :certificates, :certificate_description, :string
    add_column :certificates, :custom_message, :string
  end
end
