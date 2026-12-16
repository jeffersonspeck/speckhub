require "test_helper"

class RadarPinsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:member)
    @company = companies(:one)
    sign_in @user
  end

  test "the personal radar goes to the dashboard and leaves it" do
    @user.radar_items.create!(name: "SBIE", submission_on: Date.current + 5)
    get painel_url
    assert_select ".radar-mini", 0
    get radar_items_url
    assert_select "form[action='#{radar_pin_path}'] button", text: "Adicionar à home"

    2.times { post radar_pin_url }
    assert_equal 1, @user.radar_pins.count
    get radar_items_url
    assert_select ".alert", text: /Radar adicionado/
    get painel_url
    assert_select ".alert", 0
    assert_select ".radar-mini .radar-blip[href='#{radar_item_path(@user.radar_items.sole)}']", 1
    assert_select ".radar-legend", 0
    get radar_items_url
    assert_select "form[action='#{radar_pin_path}'] button", text: "Tirar da home"

    delete radar_pin_url
    get painel_url
    assert_select ".radar-mini", 0
  end

  test "the institution's radar is a separate choice, shown while one has access" do
    item = @company.radar_items.create!(name: "EduComp", submission_on: Date.current + 5)
    post radar_pin_url, params: { company_id: @company.id }
    assert_equal [@company], @user.radar_pins.map(&:company)

    get painel_url
    assert_select ".radar-mini", 1
    assert_select ".radar-mini .radar-blip[href='#{radar_item_path(item)}']", 1
    get painel_url(tab: "educational")
    assert_select ".radar-mini", 0
    post select_company_url, params: { company_id: @company.id }
    get painel_url(tab: "educational")
    assert_select ".radar-mini", 1

    @user.accepted_company_users.find_by!(company: @company).destroy!
    get painel_url
    assert_response :success
    assert_select ".radar-mini", 0
  end

  test "cannot pin the radar of an institution one does not belong to" do
    post radar_pin_url, params: { company_id: companies(:two).id }
    assert_empty @user.radar_pins
  end
end
