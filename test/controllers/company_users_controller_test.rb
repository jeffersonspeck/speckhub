require "test_helper"

class CompanyUsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:one)
    post select_company_url, params: { company_id: companies(:one).id }
  end

  test "lists links only from selected company" do
    get company_users_url

    assert_response :success
    assert_includes response.body, company_users(:member).role
    assert_not_includes response.body, companies(:two).name
  end

  test "renders link form without company selector" do
    get new_company_user_url

    assert_response :success
    assert_not_includes response.body, "company_user_company_id"
    assert_select "option[value='#{company_roles(:one_admin).id}']", count: 0
    assert_select "option[value='#{company_roles(:one_professor).id}']", count: 1
  end

  test "server assigns selected company to new link" do
    assert_difference("CompanyUser.count") do
      post company_users_url, params: {
        company_user: { user_id: users(:two).id, company_role_id: company_roles(:one_professor).id, company_id: companies(:two).id }
      }
    end

    assert_equal companies(:one), CompanyUser.order(:created_at).last.company
    assert_predicate CompanyUser.order(:created_at).last, :pending?
  end

  test "member without company_users permission cannot edit a membership" do
    sign_out users(:one)
    sign_in users(:member)
    post select_company_url, params: { company_id: companies(:one).id }

    get edit_company_user_url(company_users(:one))

    assert_redirected_to companies_path
  end

  test "member granted company_users edit permission can edit a membership" do
    company_role_permissions(:one_organizer_company_users).update!(can_view: true, can_edit: true)
    sign_out users(:one)
    sign_in users(:member)
    post select_company_url, params: { company_id: companies(:one).id }

    get edit_company_user_url(company_users(:one))

    assert_response :success
  end

  test "the member of an ownerless company can request ownership of their own membership" do
    ownerless = Company.create!(name: "Instituto Sem Dono")
    system_role = CompanyRole.create_system_role_for!(ownerless)
    membership = ownerless.company_users.create!(user: users(:two), company_role: system_role, status: :accepted, initiated_by: :user)
    sign_out users(:one)
    sign_in users(:two)

    patch request_ownership_company_user_url(membership)

    assert_predicate membership.reload, :requests_ownership?
  end

  test "a user cannot request ownership on someone else's membership" do
    ownerless = Company.create!(name: "Instituto Sem Dono")
    system_role = CompanyRole.create_system_role_for!(ownerless)
    membership = ownerless.company_users.create!(user: users(:two), company_role: system_role, status: :accepted, initiated_by: :user)
    sign_out users(:one)
    sign_in users(:member)

    patch request_ownership_company_user_url(membership)

    assert_redirected_to companies_url
    assert_not membership.reload.requests_ownership?
  end

  test "master can approve an ownership request" do
    ownerless = Company.create!(name: "Instituto Sem Dono")
    system_role = CompanyRole.create_system_role_for!(ownerless)
    membership = ownerless.company_users.create!(user: users(:two), company_role: system_role, status: :accepted, initiated_by: :user, requests_ownership: true)
    sign_out users(:one)
    sign_in users(:master)

    patch approve_ownership_company_user_url(membership)

    assert_redirected_to requests_company_users_url
    assert_equal users(:two).id, ownerless.reload.created_by
  end

  test "a regular member cannot approve an ownership request" do
    ownerless = Company.create!(name: "Instituto Sem Dono")
    system_role = CompanyRole.create_system_role_for!(ownerless)
    membership = ownerless.company_users.create!(user: users(:two), company_role: system_role, status: :accepted, initiated_by: :user, requests_ownership: true)

    patch approve_ownership_company_user_url(membership)

    assert_redirected_to companies_url
    assert_nil ownerless.reload.created_by
  end
end
