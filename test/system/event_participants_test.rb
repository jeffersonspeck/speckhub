require "application_system_test_case"

class EventParticipantsTest < ApplicationSystemTestCase
  setup do
    @event_participant = event_participants(:one)
  end

  test "visiting the index" do
    visit event_participants_url
    assert_selector "h1", text: "Event participants"
  end

  test "should create event participant" do
    visit event_participants_url
    click_on "New event participant"

    fill_in "Document", with: @event_participant.document
    fill_in "Document type", with: @event_participant.document_type
    fill_in "Email", with: @event_participant.email
    fill_in "Event", with: @event_participant.event_id
    fill_in "Name", with: @event_participant.name
    fill_in "Phone", with: @event_participant.phone
    click_on "Create Event participant"

    assert_text "Event participant was successfully created"
    click_on "Back"
  end

  test "should update Event participant" do
    visit event_participant_url(@event_participant)
    click_on "Edit this event participant", match: :first

    fill_in "Document", with: @event_participant.document
    fill_in "Document type", with: @event_participant.document_type
    fill_in "Email", with: @event_participant.email
    fill_in "Event", with: @event_participant.event_id
    fill_in "Name", with: @event_participant.name
    fill_in "Phone", with: @event_participant.phone
    click_on "Update Event participant"

    assert_text "Event participant was successfully updated"
    click_on "Back"
  end

  test "should destroy Event participant" do
    visit event_participant_url(@event_participant)
    click_on "Destroy this event participant", match: :first

    assert_text "Event participant was successfully destroyed"
  end
end
