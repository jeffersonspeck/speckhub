class AddRequestsOwnershipToCompanyUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :company_users, :requests_ownership, :boolean, null: false, default: false
  end
end
