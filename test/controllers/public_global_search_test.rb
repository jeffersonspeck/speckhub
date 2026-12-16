require "test_helper"

class PublicGlobalSearchTest < ActionDispatch::IntegrationTest
  test "public event search includes events from an unlinked institution" do
    event = events(:two)
    event.update!(finished: false)
    sign_in users(:member)

    get events_public_url, params: { search: "Evento Encerrado" }

    assert_response :success
    assert_includes response.body, event.name
    refute_includes response.body, events(:one).name

    get event_details_url(event)
    assert_response :success
    assert_includes response.body, event.name
  end

  test "private event never appears in global public search" do
    private_event = Event.create!(
      company: companies(:two), creator: users(:two), name: "Evento reservado global",
      start_date: 2.days.from_now, end_date: 3.days.from_now, venue_name: "Sala privada",
      published: true, public: false, finished: false
    )
    sign_in users(:member)

    get events_public_url, params: { search: private_event.name }

    assert_response :success
    assert_select ".row.g-4 .card h2", text: private_event.name, count: 0
    get event_details_url(private_event)
    assert_response :not_found
  end

  test "user can register for a global public event without institution membership" do
    user = users(:no_company)
    event = events(:one)
    sign_in user

    assert_difference("EventParticipant.count") do
      post event_event_participants_url(event), params: {
        event_participant: { phone: user.phone, email: user.email }
      }
    end

    participant = EventParticipant.order(:created_at).last
    assert_equal user, participant.user
    assert_equal event, participant.event
  end

  test "public profiles appear once in the unified people card" do
    person = users(:two)
    profile = person.create_journey_profile!(public: true, headline: "Pesquisadora participante")
    sign_in users(:member)

    get discover_url, params: { q: person.name }

    assert_response :success
    assert_select "[data-public-people]" do
      assert_select "a[href='#{public_profile_path(profile.slug)}']", text: person.name, count: 1
    end
    assert_select "[data-public-participants]", count: 0
  end
end
