class AddFieldsFilesToEvent < ActiveRecord::Migration[7.2]
  def change
    add_column :events, :need_files, :boolean, default: true
    add_column :events, :files_text, :string, default: 'Comprovante de pagamento da inscrição'
  end
end
