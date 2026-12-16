require "test_helper"

class EventParticipantTest < ActiveSupport::TestCase
  test "user can register only once per event" do
    duplicate = event_participants(:one).dup

    assert_not duplicate.valid?
    assert duplicate.errors[:user_id].any?
  end

  test "subevent requires registration in main event" do
    child = Event.create!(
      company: companies(:one), creator: users(:one), name: "Atividade isolada",
      start_date: 1.day.from_now, end_date: 2.days.from_now,
      venue_name: "Sala", need_files: false
    )
    EventEvent.create!(event: events(:one), sub_event: child)

    participant = child.event_participants.build(
      user: users(:member), name: users(:member).name, document: users(:member).document,
      document_type: users(:member).document_type, email: users(:member).email
    )

    assert_not participant.valid?
    assert_includes participant.errors[:base], "Você precisa estar inscrito no evento principal para se inscrever neste subevento."
  end
end
