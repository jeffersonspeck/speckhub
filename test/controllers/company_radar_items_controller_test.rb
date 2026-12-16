require "test_helper"

class CompanyRadarItemsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @company = companies(:one)
    @owner = users(:one)
    @member = users(:member)
    @item = @company.radar_items.create!(user: @owner, name: "SBIE 2030", acronym: "SBIE", submission_on: Date.current + 20)
  end

  test "owner manages the institution radar from the institution menu" do
    sign_in @owner
    post select_company_url, params: { company_id: @company.id }
    get company_radar_items_url(@company)
    assert_response :success
    assert_select "h1", text: I18n.t("app.navigation.company_radar"), count: 1
    assert_select ".sidebar-sublink[href='#{company_radar_items_path(@company)}']"
    assert_select ".radar-blip[href='#{company_radar_item_path(@company, @item)}']"

    get new_company_radar_item_url(@company)
    assert_response :success
    assert_select "form[action='#{company_radar_items_path(@company)}']"
    assert_select "#institution-radar", 0
    post company_radar_items_url(@company), params: { radar_item: { name: "Nova", kind: "journal" } }
    created = @company.radar_items.find_by!(name: "Nova")
    assert_redirected_to company_radar_item_url(@company, created)
    assert_empty @owner.radar_items

    get edit_company_radar_item_url(@company, created)
    assert_response :success
    patch company_radar_item_url(@company, created), params: { radar_item: { name: "Renomeada" } }
    assert_equal "Renomeada", created.reload.name
    delete company_radar_item_url(@company, created)
    assert_redirected_to company_radar_items_url(@company)
  end

  test "member sees but cannot change it until the role allows" do
    sign_in @member
    get company_radar_items_url(@company)
    assert_response :success
    assert_select "a[href='#{new_company_radar_item_path(@company)}']", 0
    get company_radar_item_url(@company, @item)
    assert_response :success
    assert_select "a[href='#{edit_company_radar_item_path(@company, @item)}']", 0
    assert_no_difference("RadarItem.count") do
      post company_radar_items_url(@company), params: { radar_item: { name: "Nova" } }
      delete company_radar_item_url(@company, @item)
    end
    patch company_radar_item_url(@company, @item), params: { radar_item: { name: "Outro" } }
    assert_equal "SBIE 2030", @item.reload.name

    company_roles(:one_organizer).company_role_permissions.find_by!(routine: "radar").update!(can_edit: true)
    assert_difference("RadarItem.count") { post company_radar_items_url(@company), params: { radar_item: { name: "Nova" } } }
  end

  test "outsiders, global viewers and the personal routes cannot change institution items" do
    sign_in users(:global_viewer)
    assert_no_difference("RadarItem.count") { post company_radar_items_url(@company), params: { radar_item: { name: "Nova" } } }

    sign_out users(:global_viewer)
    sign_in users(:two)
    get company_radar_items_url(@company)
    assert_response :redirect
    post radar_subscriptions_url, params: { radar_item_ids: [@item.id] }
    assert_empty users(:two).radar_subscriptions
    get radar_item_url(@item)
    assert_response :not_found
  end

  test "registering user does not keep control through the personal radar" do
    sign_in @owner
    patch radar_item_url(@item), params: { radar_item: { name: "Outro" } }
    assert_response :not_found
  end

  test "new personal item offers the institutions' items, which are added by reference" do
    finished = @company.radar_items.create!(name: "Encerrado", submission_on: Date.current - 1)
    sign_in @member
    get new_radar_item_url
    assert_select "#institution-radar input[value='#{@item.id}']", 1
    assert_select "#institution-radar input[value='#{finished.id}']", 0

    post radar_subscriptions_url, params: { radar_item_ids: [@item.id] }
    assert_redirected_to radar_items_url
    @item.update!(submission_on: Date.current + 3)
    get radar_items_url
    assert_select ".radar-blip.is-urgent", 1
    get radar_item_url(@item)
    assert_response :success
    get new_radar_item_url
    assert_select "#institution-radar", 0

    delete radar_subscription_url(@item)
    assert_empty RadarItem.on_radar_of(@member)
    assert RadarItem.exists?(@item.id)
  end

  test "does not offer what the user already registered" do
    @member.radar_items.create!(name: "Meu SBIE", acronym: "SBIE", year: 2030)
    sign_in @member
    get new_radar_item_url
    assert_select "#institution-radar", 0
  end

  test "research lists own items first, then those of its institutions the user belongs to" do
    other_item = companies(:two).radar_items.create!(name: "Item de outra instituição")
    own = @member.radar_items.create!(name: "Meu item")
    research = @member.research_projects.create!(title: "Pesquisa")
    sign_in @member

    get research_project_url(research)
    assert_select "#radar-options-mine input", 1
    assert_select "#radar-options-institution", 0

    [@company, companies(:two)].each { |company| research.research_institutions.create!(company: company) }
    get research_project_url(research)
    assert_select "#radar-options-mine input[value='#{own.id}']", 1
    assert_select "#radar-options-institution input", 1
    assert_select "#radar-options-institution input[value='#{@item.id}']", 1
    assert_select "#radar-options-mine + #radar-options-institution", 1

    post research_project_radar_links_url(research), params: { radar_item_ids: [own.id, @item.id, other_item.id] }
    assert_equal [own, @item].to_set, research.radar_items.to_set
    delete research_project_radar_link_url(research, @item)
    assert_equal [own], research.radar_items.reload.to_a
  end

  test "leaving the institution hides its items from the radar" do
    @member.radar_subscriptions.create!(radar_item: @item)
    assert_equal [@item], RadarItem.on_radar_of(@member).to_a

    company_users(:member).destroy!
    assert_empty RadarItem.on_radar_of(User.find(@member.id))
  end

  test "calls of an institution's event are added on its radar and offered on their own" do
    sign_in @owner
    post select_company_url, params: { company_id: @company.id }
    get new_company_radar_item_url(@company, parent_id: @item.id)
    assert_response :success
    post company_radar_items_url(@company), params: { radar_item: { parent_id: @item.id, kind: "event", name: "Trilha A" } }
    assert_redirected_to company_radar_item_url(@company, @item)
    assert_equal @company, @item.calls.sole.company
    get company_radar_item_url(@company, @item)
    assert_select "#calls .radar-row a", text: "SBIE 2030 › Trilha A"
    assert_includes RadarItem.suggestions_for(@member).map(&:full_name), "SBIE 2030 › Trilha A"
  end

  test "the institution's form searches only its own events" do
    @member.radar_items.create!(name: "SBIE pessoal")
    sign_in @owner
    post select_company_url, params: { company_id: @company.id }
    get autocomplete_url(resource: "radar_events", company_id: @company.id, q: "sbie")
    assert_equal ["SBIE 2030"], JSON.parse(response.body).fetch("results").map { |result| result["text"] }
    get autocomplete_url(resource: "radar_events", company_id: companies(:two).id, q: "sbie")
    assert_response :not_found
  end
end
