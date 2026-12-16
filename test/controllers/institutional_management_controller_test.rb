require "test_helper"

class InstitutionalManagementControllerTest < ActionDispatch::IntegrationTest
  test "membership discovery and request pages render" do
    sign_in users(:no_company)

    get discover_url
    assert_response :success
    assert_includes response.body, I18n.t("app.company_users.request_short")

    get new_membership_company_url(companies(:one))
    assert_response :success
    assert_includes response.body, company_roles(:one_professor).name

    get requests_company_users_url
    assert_response :success
  end

  test "institution owner manages roles" do
    sign_in users(:one)
    post select_company_url, params: { company_id: companies(:one).id }

    get company_roles_url
    assert_response :success
    assert_includes response.body, company_roles(:one_professor).name

    assert_difference("CompanyRole.count") do
      post company_roles_url, params: { company_role: { name: "Tutor", position: 10, active: true } }
    end
  end

  test "other institution accepts a hierarchy request" do
    sign_in users(:one)
    post select_company_url, params: { company_id: companies(:one).id }
    post company_relationships_url, params: {
      company_relationship: { target_company_id: companies(:two).id, direction: "child" }
    }
    relationship = CompanyRelationship.find_by!(parent_company: companies(:one), child_company: companies(:two))
    assert_predicate relationship, :pending?

    sign_out users(:one)
    sign_in users(:two)
    post select_company_url, params: { company_id: companies(:two).id }
    patch accept_company_relationship_url(relationship)

    assert_predicate relationship.reload, :accepted?
  end
end
