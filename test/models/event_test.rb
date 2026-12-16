require "test_helper"

class EventTest < ActiveSupport::TestCase
  test "event requires company" do
    event = Event.new(name: "Sem empresa", start_date: 1.day.from_now, end_date: 2.days.from_now, venue_name: "Local", need_files: false, creator: users(:one))

    assert_not event.valid?
    assert event.errors[:company].any?
  end

  test "registration state follows publication finish and date" do
    event = events(:one)
    assert event.open_for_registration?

    event.finished = true
    assert_not event.open_for_registration?
  end

  test "subevent predicate has question mark alias" do
    child = Event.create!(
      company: companies(:one), creator: users(:one), name: "Atividade",
      start_date: 1.day.from_now, end_date: 2.days.from_now,
      venue_name: "Sala", need_files: false
    )
    EventEvent.create!(event: events(:one), sub_event: child)

    assert child.subevent?
    assert child.is_subevent?
  end
end
