require "test_helper"

class CompaniesControllerTest < ActionDispatch::IntegrationTest
  test "index shows only institutions linked to the current user" do
    sign_in users(:member)

    get companies_url

    assert_response :success
    assert_includes response.body, companies(:one).name
    assert_not_includes response.body, companies(:two).name
    assert_not_includes response.body, new_membership_company_path(companies(:two))
  end

  test "index includes pending memberships and excludes declined memberships" do
    pending_membership = CompanyUser.create!(
      company: companies(:one),
      user: users(:no_company),
      company_role: company_roles(:one_student),
      status: :pending,
      initiated_by: :user,
      requested_by: users(:no_company)
    )
    declined_membership = CompanyUser.create!(
      company: companies(:two),
      user: users(:no_company),
      company_role: company_roles(:two_professor),
      status: :declined,
      initiated_by: :user,
      requested_by: users(:no_company)
    )
    sign_in users(:no_company)

    get companies_url

    assert_response :success
    assert_includes response.body, pending_membership.company.name
    assert_not_includes response.body, declined_membership.company.name
  end

  test "linked non owner cannot edit company" do
    sign_in users(:member)

    get edit_company_url(companies(:one))

    assert_redirected_to painel_url
  end

  test "company creator can edit company" do
    sign_in users(:one)

    get edit_company_url(companies(:one))

    assert_response :success
  end

  test "owner role is not offered in a membership request" do
    sign_in users(:no_company)

    get new_membership_company_url(companies(:two))

    assert_response :success
    assert_select "option[value='#{company_roles(:two_admin).id}']", count: 0
    assert_select "option[value='#{company_roles(:two_professor).id}']", count: 1
  end

  test "owner can transfer institution ownership to an accepted member" do
    sign_in users(:one)

    patch transfer_ownership_company_url(companies(:one)), params: { new_owner_id: users(:member).id }

    assert_redirected_to company_url(companies(:one))
    assert_equal users(:member).id, companies(:one).reload.created_by
  end

  test "non owner cannot transfer institution ownership" do
    sign_in users(:member)

    patch transfer_ownership_company_url(companies(:one)), params: { new_owner_id: users(:member).id }

    assert_redirected_to painel_url
    assert_equal users(:one).id, companies(:one).reload.created_by
  end

  test "quick_create creates an ownerless company" do
    sign_in users(:two)

    assert_difference("Company.count") do
      post quick_create_companies_url, params: { name: "Instituto Digitado" }, as: :json
    end

    assert_response :success
    company = Company.order(:created_at).last
    assert_equal "Instituto Digitado", company.name
    assert_nil company.created_by
  end

  test "quick_create is blocked when company creation is disabled" do
    PlatformRule.create!(key: "company_creation_enabled", name: "x", value_type: "boolean", value: "false")
    sign_in users(:two)

    assert_no_difference("Company.count") do
      post quick_create_companies_url, params: { name: "Instituto Digitado" }, as: :json
    end

    assert_response :forbidden
  end

  test "index includes ownerless companies for any signed in user" do
    ownerless = Company.create!(name: "Instituto Sem Dono")
    sign_in users(:no_company)

    get companies_url

    assert_response :success
    assert_includes response.body, ownerless.name
  end

  test "requesting membership on an ownerless company auto accepts with the system role" do
    ownerless = Company.create!(name: "Instituto Sem Dono")
    sign_in users(:no_company)

    assert_difference("CompanyUser.count") do
      post request_membership_company_url(ownerless)
    end

    membership = ownerless.company_users.find_by!(user: users(:no_company))
    assert_predicate membership, :accepted?
    assert_equal CompanyRole::SYSTEM_NAME, membership.company_role.name
    assert_not membership.company_role.permission_allows?("company_settings", :view)
  end
end
