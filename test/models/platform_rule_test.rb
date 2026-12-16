require "test_helper"

class PlatformRuleTest < ActiveSupport::TestCase
  test "uses defaults when a rule has not been persisted" do
    assert PlatformRule.enabled?(:event_creation_enabled)
    assert_equal 20, PlatformRule.integer(:max_events_per_company)
  end

  test "casts persisted boolean and integer values" do
    boolean_rule = PlatformRule.create!(
      key: "event_creation_enabled",
      name: "Eventos",
      value_type: "boolean",
      value: "false"
    )
    PlatformRule.create!(
      key: "max_events_per_company",
      name: "Limite",
      value_type: "integer",
      value: "7"
    )

    refute PlatformRule.enabled?(:event_creation_enabled)
    assert_equal 7, PlatformRule.integer(:max_events_per_company)

    boolean_rule.update!(active: false)
    assert PlatformRule.enabled?(:event_creation_enabled)
  end
end
