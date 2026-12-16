class AddLogoToCompanies < ActiveRecord::Migration[7.2]
  def change
    add_column :companies, :logo, :string
  end
end
