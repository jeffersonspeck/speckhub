require "test_helper"

class GlobalViewerAccessTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:global_viewer)
  end

  test "viewer can select and inspect any company" do
    post select_company_url, params: { company_id: companies(:two).id }

    assert_redirected_to painel_url

    get painel_url
    assert_response :success
    assert_includes response.body, "Speck Hub Educacional"
    assert_includes response.body, companies(:two).name

    get company_events_url(companies(:two))
    assert_response :success
    assert_includes response.body, events(:two).name
  end

  test "viewer can inspect users company links and participants" do
    post select_company_url, params: { company_id: companies(:one).id }

    get users_url
    assert_response :success
    assert_includes response.body, users(:one).email

    get company_users_url
    assert_response :success
    assert_includes response.body, company_users(:member).role

    get event_participants_url
    assert_response :success
    assert_includes response.body, event_participants(:one).name
  end

  test "viewer cannot update events or registrations" do
    event = events(:one)
    participant = event_participants(:one)

    assert_no_changes -> { event.reload.name } do
      patch company_event_url(event.company, event), params: { event: { name: "Alterado indevidamente" } }
    end
    assert_redirected_to painel_url

    assert_no_changes -> { participant.reload.phone } do
      patch event_event_participant_url(event, participant), params: {
        event_participant: { phone: "11000000000" }
      }
    end
    assert_redirected_to painel_url
  end

  test "viewer cannot generate certificates" do
    get generate_certificate_event_event_participant_url(
      events(:two),
      event_participants(:two),
      format: :pdf
    )

    assert_redirected_to painel_url
  end
end
