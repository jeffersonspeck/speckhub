class AddSystemRoleToCompanyRoles < ActiveRecord::Migration[7.2]
  def change
    add_column :company_roles, :system_role, :boolean, null: false, default: false
  end
end
