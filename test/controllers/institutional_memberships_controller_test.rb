require "test_helper"

class InstitutionalMembershipsControllerTest < ActionDispatch::IntegrationTest
  test "person requests membership and institution owner accepts it" do
    sign_in users(:no_company)
    post request_membership_company_url(companies(:one)), params: {
      company_user: { company_role_id: company_roles(:one_student).id }
    }

    membership = CompanyUser.find_by!(company: companies(:one), user: users(:no_company))
    assert_predicate membership, :pending?
    assert_predicate membership, :initiated_by_user?
    refute users(:no_company).reload.linked_to_company?(companies(:one))

    sign_out users(:no_company)
    sign_in users(:one)
    patch accept_company_user_url(membership)

    assert_predicate membership.reload, :accepted?
    assert users(:no_company).reload.linked_to_company?(companies(:one))
  end

  test "institution invitation must be accepted by invited person" do
    sign_in users(:one)
    post select_company_url, params: { company_id: companies(:one).id }
    post company_users_url, params: {
      company_user: { user_id: users(:no_company).id, company_role_id: company_roles(:one_researcher).id }
    }
    membership = CompanyUser.find_by!(company: companies(:one), user: users(:no_company))
    refute users(:no_company).reload.linked_to_company?(companies(:one))

    sign_out users(:one)
    sign_in users(:no_company)
    patch accept_company_user_url(membership)

    assert_predicate membership.reload, :accepted?
  end

  test "person cannot alter their institutional role" do
    membership = company_users(:member)
    original_role = membership.company_role
    sign_in users(:member)

    patch company_user_url(membership), params: { company_user: { company_role_id: company_roles(:one_coordinator).id } }

    assert_redirected_to painel_url
    assert_equal original_role, membership.reload.company_role
  end

  test "institution owner can alter a member role" do
    membership = company_users(:member)
    sign_in users(:one)
    post select_company_url, params: { company_id: companies(:one).id }

    patch company_user_url(membership), params: { company_user: { company_role_id: company_roles(:one_coordinator).id } }

    assert_equal company_roles(:one_coordinator), membership.reload.company_role
  end

  test "member visibility setting hides the list from institution details" do
    sign_in users(:member)
    get company_url(companies(:one))
    assert_includes response.body, I18n.t("app.companies.members")

    companies(:one).update!(show_members: false)
    get company_url(companies(:one))
    assert_not_includes response.body, I18n.t("app.companies.members")
  end

  test "pending personal membership appears in institution search" do
    sign_in users(:no_company)
    post request_membership_company_url(companies(:one)), params: {
      company_user: { company_role_id: company_roles(:one_student).id }
    }

    get companies_url

    assert_response :success
    assert_includes response.body, companies(:one).name
    assert_includes response.body, I18n.t("app.company_users.awaiting_institution")
    assert_includes response.body, company_roles(:one_student).name
  end

  test "institution invitation is accepted from institution search" do
    membership = CompanyUser.create!(
      company: companies(:one),
      user: users(:no_company),
      company_role: company_roles(:one_researcher),
      status: :pending,
      initiated_by: :institution,
      requested_by: users(:one)
    )
    sign_in users(:no_company)

    get companies_url
    assert_includes response.body, I18n.t("app.company_users.invitation_pending")

    patch accept_company_user_url(membership)
    assert_redirected_to mine_company_users_url
    assert_predicate membership.reload, :accepted?
  end

  test "institution page shows only incoming requests among pending memberships" do
    incoming = CompanyUser.create!(
      company: companies(:one),
      user: users(:no_company),
      company_role: company_roles(:one_student),
      status: :pending,
      initiated_by: :user,
      requested_by: users(:no_company)
    )
    outgoing = CompanyUser.create!(
      company: companies(:one),
      user: users(:two),
      company_role: company_roles(:one_researcher),
      status: :pending,
      initiated_by: :institution,
      requested_by: users(:one)
    )
    sign_in users(:one)
    post select_company_url, params: { company_id: companies(:one).id }

    get company_users_url

    assert_includes response.body, incoming.user.name
    assert_not_includes response.body, outgoing.user.name
  end

  test "mine shows only requests from the selected institution" do
    selected_request = CompanyUser.create!(
      company: companies(:one), user: users(:no_company), company_role: company_roles(:one_student),
      status: :pending, initiated_by: :user, requested_by: users(:no_company)
    )
    other_request = CompanyUser.create!(
      company: companies(:two), user: users(:member), company_role: company_roles(:two_professor),
      status: :pending, initiated_by: :user, requested_by: users(:member)
    )
    sign_in users(:one)
    post select_company_url, params: { company_id: companies(:one).id }

    get mine_company_users_url

    assert_response :success
    assert_select "form.company-selector-form[action='#{select_company_path}']"
    assert_select "#company_id[value='#{companies(:one).id}']"
    assert_select "#company_id_search[value='#{companies(:one).name}']"
    assert_includes response.body, selected_request.user.name
    assert_not_includes response.body, other_request.user.name
    assert_select "a[href='#{company_users_path}']", text: I18n.t("membership_workspace.manage_links")
  end

  test "mine hides institution requests from members without management permission" do
    request = CompanyUser.create!(
      company: companies(:one), user: users(:no_company), company_role: company_roles(:one_student),
      status: :pending, initiated_by: :user, requested_by: users(:no_company)
    )
    sign_in users(:member)
    post select_company_url, params: { company_id: companies(:one).id }

    get mine_company_users_url

    assert_response :success
    assert_select "form.company-selector-form[action='#{select_company_path}']"
    assert_not_includes response.body, request.user.name
    assert_select "a[href='#{company_users_path}']", text: I18n.t("membership_workspace.manage_links"), count: 0
  end
end
