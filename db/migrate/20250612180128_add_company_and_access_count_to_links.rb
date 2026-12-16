class AddCompanyAndAccessCountToLinks < ActiveRecord::Migration[7.2]
  def change
    add_reference :links, :company, null: false, foreign_key: true
    add_column :links, :access_count, :integer
  end
end
