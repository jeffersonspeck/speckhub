require "test_helper"

class EventParticipantsControllerTest < ActionDispatch::IntegrationTest
  test "registration always belongs to current user" do
    sign_in users(:member)

    assert_difference("EventParticipant.count") do
      post event_event_participants_url(events(:one)), params: {
        event_participant: {
          user_id: users(:two).id,
          name: "Nome adulterado",
          document: "999",
          document_type: "CPF",
          phone: "11988887777",
          email: "member-registration@example.com"
        }
      }
    end

    participant = EventParticipant.order(:created_at).last
    assert_equal users(:member), participant.user
    assert_equal users(:member).name, participant.name
    assert_equal users(:member).document, participant.document
    assert_redirected_to event_event_participant_url(events(:one), participant)
  end

  test "unlinked user can register for a public event" do
    sign_in users(:two)

    get new_event_event_participant_url(events(:one))

    assert_response :success
  end

  test "registration is blocked after event closes" do
    sign_in users(:two)
    EventParticipant.where(event: events(:two), user: users(:two)).delete_all

    get new_event_event_participant_url(events(:two))

    assert_redirected_to event_url(events(:two))
  end

  test "participant lookup is scoped to nested event" do
    sign_in users(:one)

    get event_event_participant_url(events(:one), event_participants(:two))

    assert_redirected_to painel_url
  end

  test "event manager can approve registration" do
    sign_in users(:one)
    participant = event_participants(:one)

    patch toggle_approval_event_event_participant_url(events(:one), participant)

    assert participant.reload.approved?
    assert_redirected_to event_event_participant_url(events(:one), participant)
  end

  test "approved participant can generate certificate after event finishes" do
    sign_in users(:two)

    certificate_templates(:two).update_column(:layout_structure, { "participant_name" => { "x" => 100, "y" => 100, "width" => 500, "font_size" => 24 } })

    get generate_certificate_event_event_participant_url(events(:two), event_participants(:two), format: :pdf)

    assert_response :success
    assert_equal "application/pdf", response.media_type
  end
  test "participant can render own registration" do
    sign_in users(:one)

    get event_event_participant_url(events(:one), event_participants(:one))

    assert_response :success
    assert_includes response.body, "Ficha de inscrição"
  end
end
