require "test_helper"

class PlatformRulesAccessTest < ActionDispatch::IntegrationTest
  test "admin sees platform rules only in the administration menu" do
    sign_in users(:admin)

    get painel_url

    assert_response :success
    groups = css_select(".sidebar-group")
    educational_group = groups.find { |group| group.at_css(".sidebar-group-toggle")&.text.to_s.include?(I18n.t("app.navigation.educational_management")) }
    administration_group = groups.find { |group| group.at_css(".sidebar-group-toggle")&.text.to_s.include?(I18n.t("app.navigation.administration")) }

    assert educational_group
    assert administration_group
    assert_empty educational_group.css("a[href='#{users_path}']")
    assert_empty educational_group.css("a[href='#{platform_rules_path}']")
    assert_equal 1, administration_group.css("a[href='#{users_path}']").count
    assert_equal 1, administration_group.css("a[href='#{platform_rules_path}']").count
  end

  test "master sees platform rules in platform administration" do
    sign_in users(:master)

    get painel_url

    assert_response :success
    assert_select ".panel-sidebar a[href='#{platform_rules_path}']", count: 1
    assert_select ".panel-sidebar a[href='#{users_path}']", count: 1
  end

  test "regular users do not see or access platform rules" do
    sign_in users(:member)

    get painel_url
    assert_select "a[href='#{platform_rules_path}']", count: 0
    assert_select "a[href='#{users_path}']", count: 0

    get platform_rules_url
    assert_redirected_to painel_url
  end

  test "global viewers cannot access platform rules" do
    sign_in users(:global_viewer)

    get platform_rules_url

    assert_redirected_to painel_url

    get painel_url
    assert_select "a[href='#{users_path}']", count: 0
  end
end
