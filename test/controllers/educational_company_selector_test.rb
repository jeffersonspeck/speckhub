require "test_helper"

class EducationalCompanySelectorTest < ActionDispatch::IntegrationTest
  test "educational management screens render one shared company selector" do
    sign_in users(:one)
    post select_company_url, params: { company_id: companies(:one).id }

    urls = [
      companies_url,
      mine_company_users_url,
      company_users_url,
      company_roles_url,
      company_relationships_url,
      company_events_url(companies(:one)),
      event_participants_url,
      certificate_templates_url,
      certificate_elements_url,
      company_links_url(companies(:one))
    ]

    urls.each do |url|
      get url

      assert_response :success, url
      assert_select ".company-context-selector", count: 1
      assert_select "form.company-selector-form[action='#{select_company_path}']", count: 1 do
        assert_select "input[name='return_to']", count: 1
      end
    end
  end

  test "company selector lists only institutions linked to a regular user" do
    sign_in users(:member)

    get autocomplete_url(resource: "companies", format: :json), params: { q: "Empresa" }

    assert_response :success
    company_ids = JSON.parse(response.body).fetch("results").pluck("id")
    assert_includes company_ids, companies(:one).id
    assert_not_includes company_ids, companies(:two).id
  end

  test "switching company keeps a creation form open" do
    sign_in users(:admin)
    post select_company_url, params: { company_id: companies(:one).id }

    get new_company_role_url
    assert_response :success

    post select_company_url, params: {
      company_id: companies(:two).id,
      return_to: new_company_role_path
    }

    assert_redirected_to new_company_role_path

    follow_redirect!
    assert_response :success
    assert_select "#company_id[value='#{companies(:two).id}']"
  end

  test "switching company rewrites nested educational routes" do
    sign_in users(:admin)

    post select_company_url, params: {
      company_id: companies(:two).id,
      return_to: "/companies/__company_id__/events/new"
    }

    assert_redirected_to new_company_event_path(companies(:two))
  end
end
