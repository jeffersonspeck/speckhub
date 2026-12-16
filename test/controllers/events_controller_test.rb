require "test_helper"

class EventsControllerTest < ActionDispatch::IntegrationTest
  test "linked user can list company events" do
    sign_in users(:member)

    get company_events_url(companies(:one))

    assert_response :success
    assert_includes response.body, events(:one).name
  end

  test "unlinked user cannot access company events" do
    sign_in users(:two)

    get company_events_url(companies(:one))

    assert_redirected_to painel_url
  end

  test "server assigns company and creator when creating event" do
    sign_in users(:member)

    assert_difference("Event.count") do
      post company_events_url(companies(:one)), params: {
        event: {
          name: "Evento Seguro",
          start_date: 3.days.from_now,
          end_date: 4.days.from_now,
          venue_name: "Auditório",
          need_files: false,
          company_id: companies(:two).id,
          created_by: users(:two).id
        }
      }
    end

    event = Event.order(:created_at).last
    assert_equal companies(:one), event.company
    assert_equal users(:member), event.creator
    assert_redirected_to company_events_url(companies(:one))
  end

  test "user can open a public event from an unlinked company" do
    sign_in users(:member)

    get event_url(events(:two))

    assert_response :success
    assert_includes response.body, events(:two).name
  end
  test "linked user can render event details" do
    sign_in users(:member)

    get event_url(events(:one))

    assert_response :success
    assert_includes response.body, "Evento Aberto"
    assert_includes response.body, "Inscrever-se"
  end
  test "user without linked company can access public events globally" do
    sign_in users(:no_company)

    get events_public_url

    assert_response :success
    assert_includes response.body, events(:one).name
  end
end
