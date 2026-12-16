require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "authenticated user can open dashboard" do
    sign_in users(:member)

    get painel_url

    assert_response :success
    assert_includes response.body, "Minhas Informa"
    refute_includes response.body, companies(:one).name
  end
  test "dashboard loads bootstrap dropdown dependencies once and in order" do
    sign_in users(:member)

    get painel_url

    assert_response :success
    assert_select "script[type='module']", count: 1, text: /import "application"/
    assert_select ".panel-topbar [data-bs-toggle='dropdown']", count: 3

    application_source = Rails.root.join("app/javascript/application.js").read
    popper_position = application_source.index('import "@popperjs/core";')
    bootstrap_position = application_source.index('import "bootstrap";')

    assert popper_position, "Popper must be imported before Bootstrap dropdowns are initialized"
    assert bootstrap_position, "Bootstrap must be imported by the application module"
    assert_operator popper_position, :<, bootstrap_position
    refute_includes application_source, 'import "jquery";'
  end

  test "the dashboard opens with the shortcuts, then the radar and the folded summary" do
    users(:member).radar_pins.create!
    sign_in users(:member)

    get painel_url

    assert_select ".dashboard-grid ~ .radar-minis ~ details.dashboard-summary:not([open]) .metric-card", 4
  end
end
