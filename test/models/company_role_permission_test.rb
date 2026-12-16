require "test_helper"

class CompanyRolePermissionTest < ActiveSupport::TestCase
  test "ensure_defaults_for! seeds every routine with the routine's own default booleans" do
    role = company_roles(:one_professor)
    role.company_role_permissions.destroy_all

    CompanyRolePermission.ensure_defaults_for!(role)
    permissions = role.company_role_permissions.reload.index_by(&:routine)

    assert_equal CompanyRolePermission::ROUTINES.keys.sort, permissions.keys.sort
    assert permissions["events"].can_view?
    assert permissions["events"].can_list?
    assert_not permissions["events"].can_edit?
    assert_not permissions["company_users"].can_view?
    assert permissions["links"].can_edit?
    assert permissions["links"].can_delete?
  end

  test "the Administrador role always gets full permissions regardless of routine defaults" do
    role = company_roles(:one_admin)
    role.company_role_permissions.destroy_all

    CompanyRolePermission.ensure_defaults_for!(role)
    permissions = role.company_role_permissions.reload

    assert permissions.all?(&:can_view?)
    assert permissions.all?(&:can_list?)
    assert permissions.all?(&:can_edit?)
    assert permissions.all?(&:can_delete?)
  end

  test "ensure_defaults_for! does not overwrite an already customized permission" do
    role = company_roles(:one_professor)
    permission = role.company_role_permissions.find_by(routine: "events")
    permission.update!(can_edit: true)

    CompanyRolePermission.ensure_defaults_for!(role)

    assert permission.reload.can_edit?
  end

  test "routine must be one of the known routine keys" do
    permission = CompanyRolePermission.new(company_role: company_roles(:one_professor), routine: "unknown_routine")

    assert_not permission.valid?
    assert permission.errors.of_kind?(:routine, :inclusion)
  end

  test "allows? maps action symbols to the matching boolean column" do
    permission = CompanyRolePermission.new(can_view: true, can_list: false, can_edit: true, can_delete: false)

    assert permission.allows?(:view)
    assert_not permission.allows?(:list)
    assert permission.allows?(:edit)
    assert_not permission.allows?(:delete)
  end
end
