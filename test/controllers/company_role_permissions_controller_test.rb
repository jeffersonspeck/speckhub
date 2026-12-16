require "test_helper"

class CompanyRolePermissionsControllerTest < ActionDispatch::IntegrationTest
  test "owner can view and update a role's permission matrix" do
    sign_in users(:one)
    post select_company_url, params: { company_id: companies(:one).id }

    get edit_company_role_company_role_permissions_url(company_roles(:one_organizer))
    assert_response :success

    patch company_role_company_role_permissions_url(company_roles(:one_organizer)), params: {
      permissions: { "company_users" => { can_view: "1", can_list: "1", can_edit: "1", can_delete: "0" } }
    }

    assert_redirected_to company_roles_path
    permission = company_roles(:one_organizer).company_role_permissions.find_by(routine: "company_users")
    assert permission.can_view?
    assert permission.can_list?
    assert permission.can_edit?
    assert_not permission.can_delete?
  end

  test "a member cannot manage the permission matrix even when granted company_roles edit" do
    company_role_permissions(:one_organizer_company_roles).update!(can_view: true, can_list: true, can_edit: true)
    sign_in users(:member)
    post select_company_url, params: { company_id: companies(:one).id }

    get edit_company_role_company_role_permissions_url(company_roles(:one_organizer))

    assert_redirected_to painel_url
  end
end
