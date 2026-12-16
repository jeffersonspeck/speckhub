class AddOwnerMembershipsToCompanies < ActiveRecord::Migration[8.1]
  OWNER_ROLE_NAME = "Administrador".freeze

  class MigrationCompany < ActiveRecord::Base
    self.table_name = "companies"
  end

  class MigrationCompanyRole < ActiveRecord::Base
    self.table_name = "company_roles"
  end

  class MigrationCompanyUser < ActiveRecord::Base
    self.table_name = "company_users"
  end

  def up
    add_column :company_roles, :requestable, :boolean, null: false, default: true

    MigrationCompanyRole.reset_column_information
    MigrationCompanyUser.reset_column_information

    MigrationCompanyRole.where(name: OWNER_ROLE_NAME).update_all(requestable: false)

    MigrationCompany.where.not(created_by: nil).find_each do |company|
      owner_role = MigrationCompanyRole.find_or_create_by!(company_id: company.id, name: OWNER_ROLE_NAME) do |role|
        role.position = MigrationCompanyRole.where(company_id: company.id).maximum(:position).to_i + 1
        role.active = true
        role.requestable = false
      end
      owner_role.update!(requestable: false) if owner_role.requestable?

      membership = MigrationCompanyUser.find_or_initialize_by(company_id: company.id, user_id: company.created_by)
      membership.company_role_id ||= owner_role.id
      membership.status = "accepted"
      membership.initiated_by = "institution"
      membership.requested_by_id = company.created_by
      membership.responded_at ||= Time.current
      membership.save!
    end
  end

  def down
    remove_column :company_roles, :requestable
  end
end
