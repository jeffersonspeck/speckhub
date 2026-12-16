require "test_helper"

class PlatformOrganizationTest < ActionDispatch::IntegrationTest
  test "regular user dashboard separates personal and educational data" do
    sign_in users(:member)

    get painel_url
    assert_response :success
    assert_select ".nav-link.active", text: "Pessoal"
    assert_includes response.body, "Minhas Informações"
    assert_includes response.body, "Minhas Pesquisas"
    refute_includes response.body, companies(:one).name

    post select_company_url, params: { company_id: companies(:one).id }
    get painel_url(tab: "educational")

    assert_response :success
    assert_select ".nav-link.active", text: "Educacional"
    assert_includes response.body, companies(:one).name
    assert_includes response.body, events(:one).name
  end

  test "selected institution blocks another administrative context but permits its public event" do
    CompanyUser.create!(
      user: users(:member), company: companies(:two), company_role: company_roles(:two_professor),
      status: :accepted, initiated_by: :institution
    )
    sign_in users(:member)
    post select_company_url, params: { company_id: companies(:one).id }

    get company_events_url(companies(:two))
    assert_redirected_to painel_url

    get event_url(events(:two))
    assert_response :success
    assert_includes response.body, events(:two).name
  end

  test "event related links are grouped under a nested Eventos submenu in the sidebar" do
    sign_in users(:one)
    post select_company_url, params: { company_id: companies(:one).id }

    get painel_url(tab: "educational")

    assert_response :success
    assert_select ".sidebar-subgroup" do
      assert_select "a[href='#{company_events_path(companies(:one))}']"
      assert_select "a[href='#{event_participants_path}']"
      assert_select "a[href='#{certificate_templates_path}']"
      assert_select "a[href='#{certificate_elements_path}']"
      assert_select "a[href='#{company_links_path(companies(:one))}']"
    end
    assert_select ".sidebar-submenu > .sidebar-sublink-row a[href='#{mine_company_users_path}']"
    assert_select ".sidebar-subgroup a[href='#{mine_company_users_path}']", count: 0
  end

  test "sidebar items can be favorited and show up on the personal dashboard" do
    sign_in users(:one)
    post select_company_url, params: { company_id: companies(:one).id }

    post toggle_navigation_favorite_url, params: { key: "research_projects" }
    post toggle_navigation_favorite_url, params: { key: "company_events" }

    get painel_url

    assert_response :success
    assert_select ".sidebar-favorite-btn.is-favorited", count: 2
    assert_select ".dashboard-panel a.quick-action[href='#{research_projects_path}']"
    assert_select ".dashboard-panel a.quick-action[href='#{company_events_path(companies(:one))}']"
  end

  test "master has a global dashboard and no personal routines" do
    sign_in users(:master)

    get painel_url
    assert_response :success
    assert_includes response.body, "Painel master da plataforma"
    assert_includes response.body, "Gestão da plataforma"
    refute_includes response.body, "Minhas Pesquisas"
    refute_includes response.body, "Minha jornada"

    get research_projects_url
    assert_redirected_to painel_url

    get curriculum_item_types_url
    assert_response :success

    get edit_profile_seo_setting_url
    assert_response :success
  end
end
