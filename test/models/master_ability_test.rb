require "test_helper"

class MasterAbilityTest < ActiveSupport::TestCase
  test "master governs all site data and platform settings" do
    master = users(:master)
    ability = Ability.new(master)

    assert ability.can?(:read, events(:one))
    assert ability.can?(:toggle_active, users(:member))
    assert ability.can?(:toggle_active, companies(:one))
    assert ability.can?(:manage, PlatformRule)
    refute ability.can?(:toggle_active, users(:admin))
    refute ability.can?(:toggle_active, master)
    assert ability.can?(:update, events(:one))
  end

  test "inactive users cannot authenticate" do
    user = users(:member)
    user.active = false

    refute user.active_for_authentication?
    assert_equal :inactive, user.inactive_message
  end
end
