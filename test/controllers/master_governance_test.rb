require "test_helper"

class MasterGovernanceTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:master)
  end

  test "master can deactivate and reactivate a regular user" do
    target = users(:member)

    patch toggle_active_user_url(target)
    refute target.reload.active?
    assert_redirected_to users_url

    patch toggle_active_user_url(target)
    assert target.reload.active?
  end

  test "master cannot deactivate privileged users or itself" do
    [users(:admin), users(:master)].each do |target|
      assert_no_changes -> { target.reload.active? } do
        patch toggle_active_user_url(target)
      end
      assert_redirected_to users_url
    end
  end

  test "master can deactivate a company and linked users lose access" do
    company = companies(:one)

    patch toggle_active_company_url(company)
    refute company.reload.active?

    sign_out users(:master)
    sign_in users(:member)
    get company_events_url(company)

    assert_redirected_to painel_url
  end

  test "master can configure platform rules" do
    get platform_rules_url
    assert_response :success
    assert_equal PlatformRule::RULES.size, PlatformRule.count

    rule = PlatformRule.find_by!(key: "event_registration_enabled")
    patch platform_rule_url(rule), params: { platform_rule: { value: "false", active: true } }

    assert_redirected_to platform_rules_url
    refute PlatformRule.enabled?(:event_registration_enabled)
  end

  test "global viewer cannot change governance state" do
    sign_out users(:master)
    sign_in users(:global_viewer)

    assert_no_changes -> { users(:member).reload.active? } do
      patch toggle_active_user_url(users(:member))
    end
    assert_redirected_to painel_url
  end
end
