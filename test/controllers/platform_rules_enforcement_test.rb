require "test_helper"

class PlatformRulesEnforcementTest < ActionDispatch::IntegrationTest
  test "disabled company creation rule blocks regular users" do
    create_boolean_rule("company_creation_enabled", false)
    sign_in users(:no_company)

    get new_company_url

    assert_redirected_to companies_url
  end

  test "disabled event creation rule blocks organizers" do
    create_boolean_rule("event_creation_enabled", false)
    sign_in users(:member)

    get new_company_event_url(companies(:one))

    assert_redirected_to company_events_url(companies(:one))
  end

  test "disabled registration rule blocks new registrations" do
    create_boolean_rule("event_registration_enabled", false)
    sign_in users(:member)

    get new_event_event_participant_url(events(:one))

    assert_redirected_to event_url(events(:one))
  end

  test "disabled certificate rule blocks issuance" do
    create_boolean_rule("certificate_issuance_enabled", false)
    sign_in users(:two)

    get generate_certificate_event_event_participant_url(
      events(:two),
      event_participants(:two),
      format: :pdf
    )

    assert_redirected_to event_event_participant_url(events(:two), event_participants(:two))
  end

  test "inactive user is signed out on the next request" do
    user = users(:member)
    sign_in user
    user.update!(active: false)

    get painel_url

    assert_redirected_to new_user_session_url
  end

  private

  def create_boolean_rule(key, value)
    definition = PlatformRule::RULES.fetch(key)
    PlatformRule.create!(
      key: key,
      name: definition[:name],
      description: definition[:description],
      value_type: "boolean",
      value: value.to_s,
      active: true
    )
  end
end
