class CreateCompanyRolePermissions < ActiveRecord::Migration[8.1]
  class MigrationCompanyRole < ActiveRecord::Base
    self.table_name = "company_roles"
  end

  class MigrationCompanyRolePermission < ActiveRecord::Base
    self.table_name = "company_role_permissions"
  end

  # Defaults mirror each routine's current (pre-feature) effective access so that
  # applying this migration does not change behavior for any existing company.
  DEFAULTS = {
    "company_settings" => { can_view: false, can_list: false, can_edit: false, can_delete: false }, # owner-only today
    "company_roles" => { can_view: false, can_list: false, can_edit: false, can_delete: false }, # owner-only today
    "company_users" => { can_view: false, can_list: false, can_edit: false, can_delete: false }, # owner-only today
    "company_relationships" => { can_view: false, can_list: false, can_edit: false, can_delete: false }, # owner-only today
    "events" => { can_view: true, can_list: true, can_edit: false, can_delete: false }, # read open to members; edit/delete of others' events is creator/owner only today
    "event_participants" => { can_view: false, can_list: false, can_edit: false, can_delete: false }, # manager/self only today
    "certificates" => { can_view: true, can_list: true, can_edit: false, can_delete: false }, # read open; management is event-manager only today
    "certificate_templates" => { can_view: true, can_list: true, can_edit: true, can_delete: true }, # fully open to any member today
    "links" => { can_view: true, can_list: true, can_edit: true, can_delete: true } # fully open to any member today
  }.freeze

  def up
    create_table :company_role_permissions do |t|
      t.references :company_role, null: false, foreign_key: true
      t.string :routine, null: false
      t.boolean :can_view, null: false, default: false
      t.boolean :can_list, null: false, default: false
      t.boolean :can_edit, null: false, default: false
      t.boolean :can_delete, null: false, default: false
      t.timestamps
    end
    add_index :company_role_permissions, %i[company_role_id routine], unique: true

    MigrationCompanyRole.reset_column_information
    MigrationCompanyRolePermission.reset_column_information
    now = Time.current

    MigrationCompanyRole.find_each do |role|
      owner = role.name == "Administrador"
      DEFAULTS.each do |routine, defaults|
        attrs = owner ? { can_view: true, can_list: true, can_edit: true, can_delete: true } : defaults
        MigrationCompanyRolePermission.create!(
          company_role_id: role.id, routine: routine, created_at: now, updated_at: now, **attrs
        )
      end
    end
  end

  def down
    drop_table :company_role_permissions
  end
end
