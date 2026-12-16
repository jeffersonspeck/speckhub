class CreateInstitutionalMemberships < ActiveRecord::Migration[8.1]
  DEFAULT_ROLES = ["Professor", "Aluno", "Pesquisador", "Coordenador", "Colaborador"].freeze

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
    add_column :companies, :show_members, :boolean, null: false, default: true

    create_table :company_roles do |t|
      t.references :company, null: false, foreign_key: true
      t.string :name, null: false
      t.boolean :active, null: false, default: true
      t.integer :position, null: false, default: 0
      t.timestamps
    end
    add_index :company_roles, %i[company_id name], unique: true

    add_reference :company_users, :company_role, foreign_key: true
    add_column :company_users, :status, :string, null: false, default: "pending"
    add_column :company_users, :initiated_by, :string, null: false, default: "institution"
    add_reference :company_users, :requested_by, foreign_key: { to_table: :users }
    add_column :company_users, :responded_at, :datetime

    MigrationCompanyRole.reset_column_information
    MigrationCompanyUser.reset_column_information
    now = Time.current

    MigrationCompany.find_each do |company|
      names = DEFAULT_ROLES + MigrationCompanyUser.where(company_id: company.id).where.not(role: [nil, ""]).distinct.pluck(:role)
      names.uniq.each_with_index do |name, position|
        MigrationCompanyRole.create!(company_id: company.id, name: name, position: position, created_at: now, updated_at: now)
      end
    end

    MigrationCompanyUser.find_each do |membership|
      role = MigrationCompanyRole.find_by(company_id: membership.company_id, name: membership.role.presence || "Colaborador")
      membership.update_columns(company_role_id: role.id, status: "accepted", initiated_by: "institution", responded_at: membership.created_at)
    end

    change_column_null :company_users, :company_role_id, false
    add_index :company_users, %i[company_id status]
    add_index :company_users, %i[user_id status]
    remove_column :company_users, :role, :string

    create_table :company_relationships do |t|
      t.references :parent_company, null: false, foreign_key: { to_table: :companies }
      t.references :child_company, null: false, foreign_key: { to_table: :companies }
      t.references :requester_company, null: false, foreign_key: { to_table: :companies }
      t.string :status, null: false, default: "pending"
      t.datetime :responded_at
      t.timestamps
    end
    add_index :company_relationships, %i[parent_company_id child_company_id], unique: true, name: "index_company_relationships_on_parent_and_child"
    add_check_constraint :company_relationships, "parent_company_id <> child_company_id", name: "company_relationships_different_companies"
  end

  def down
    drop_table :company_relationships
    add_column :company_users, :role, :string
    MigrationCompanyUser.reset_column_information
    MigrationCompanyRole.reset_column_information
    MigrationCompanyUser.find_each do |membership|
      membership.update_column(:role, MigrationCompanyRole.find(membership.company_role_id).name)
    end
    remove_index :company_users, %i[user_id status]
    remove_index :company_users, %i[company_id status]
    remove_column :company_users, :responded_at
    remove_reference :company_users, :requested_by, foreign_key: { to_table: :users }
    remove_column :company_users, :initiated_by
    remove_column :company_users, :status
    remove_reference :company_users, :company_role, foreign_key: true
    drop_table :company_roles
    remove_column :companies, :show_members
  end
end
