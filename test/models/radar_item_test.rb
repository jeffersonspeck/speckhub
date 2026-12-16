require "test_helper"

class RadarItemTest < ActiveSupport::TestCase
  TODAY = Date.new(2026, 12, 14)

  def build(**attributes)
    RadarItem.new({ user: users(:member), name: "Congresso" }.merge(attributes))
  end

  test "the camera-ready date comes after the decision and before the event" do
    item = build(submission_on: TODAY + 5, notification_on: TODAY + 20, camera_ready_on: TODAY + 35, starts_on: TODAY + 60, ends_on: TODAY + 62)

    assert_equal %i[submission_on notification_on camera_ready_on starts_on], item.schedule(TODAY).map(&:field)
    assert_equal [:camera_ready_on, 14], item.next_milestone(TODAY + 21).to_a.values_at(0, 2)
    assert_predicate build(camera_ready_on: TODAY + 1), :dated?
  end

  test "the next date takes over when the previous one passes" do
    item = build(submission_on: TODAY + 5, notification_on: TODAY + 20, starts_on: TODAY + 60, ends_on: TODAY + 62)

    assert_equal [:submission_on, 5], item.next_milestone(TODAY).to_a.values_at(0, 2)
    assert_equal [:submission_on, 0], item.next_milestone(TODAY + 5).to_a.values_at(0, 2)
    assert_equal [:notification_on, 14], item.next_milestone(TODAY + 6).to_a.values_at(0, 2)
    assert_equal :ongoing, item.next_milestone(TODAY + 61).field
    assert_nil item.next_milestone(TODAY + 63)
    assert_nil build.next_milestone(TODAY)
  end

  test "rejects unsafe addresses, inverted dates and unsupported images" do
    item = build(url: "javascript:alert(1)", starts_on: TODAY, ends_on: TODAY - 1)
    item.image.attach(io: StringIO.new("<svg xmlns='http://www.w3.org/2000/svg'/>"), filename: "a.svg", content_type: "image/svg+xml")

    refute item.valid?
    assert item.errors.of_kind?(:url, :invalid)
    assert item.errors.of_kind?(:ends_on, :before_start)
    assert item.errors.of_kind?(:image, :unsupported_image)
    assert build(url: " https://example.org/cfp ").valid?
  end

  test "distance to the center shrinks as the date approaches" do
    distances = [0, 1, 7, 8, 30, 90, 180, 365].map { |days| RadarLayout.distance_for(days) }

    assert_equal distances.sort, distances
    assert_equal distances.uniq, distances
    assert_equal 1.0, RadarLayout.distance_for(900)
  end

  test "layout separates dated, undated and finished items without overlaps" do
    items = 8.times.map { |index| build(submission_on: TODAY + 20).tap { |item| item.id = 1 + index * 144 } }
    undated = build
    finished = build(submission_on: TODAY - 1)
    layout = RadarLayout.new(items + [undated, finished], today: TODAY)

    assert_equal 8, layout.blips.size
    assert_equal [undated.object_id], layout.undated.map(&:object_id)
    assert_equal [finished.object_id], layout.finished.map(&:object_id)
    layout.blips.combination(2) { |a, b| assert_operator Math.hypot(a.x - b.x, a.y - b.y), :>=, RadarLayout::MIN_GAP - 0.1 }
  end

  test "every upcoming date gets its own place on the radar" do
    item = build(submission_on: TODAY - 1, notification_on: TODAY + 20, starts_on: TODAY + 200, ends_on: TODAY + 203).tap { |record| record.id = 7 }
    layout = RadarLayout.new([item], today: TODAY)

    assert_equal [-1, 20, 200], item.schedule(TODAY).map(&:days)
    assert_equal %i[notification_on starts_on], layout.blips.map { |blip| blip.milestone.field }
    near, far = layout.blips.map { |blip| Math.hypot(blip.x - 50, blip.y - 50) }
    assert_operator near, :<, far
    assert_equal [:notification_on], layout.upcoming.map { |_, milestone| milestone.field }
  end

  test "calls do not repeat the date of an event that is on the same radar" do
    main = build(starts_on: TODAY + 60).tap { |record| record.id = 1 }
    call = build(name: "WEI", parent: main, submission_on: TODAY + 5).tap { |record| record.id = 2 }

    assert_equal [[call, :submission_on], [main, :starts_on]], RadarLayout.new([main, call], today: TODAY).blips.map { |blip| [blip.item, blip.milestone.field] }
    assert_equal 2, RadarLayout.new([call], today: TODAY).blips.size
  end

  test "a call follows its event: type, dates and removal" do
    user = users(:member)
    today = Date.current
    main = user.radar_items.create!(name: "CSBC", starts_on: today + 60, ends_on: today + 64)
    call = user.radar_items.create!(name: "WEI", parent: main, submission_on: today + 5)
    assert_equal :submission_on, call.next_milestone.field
    assert_equal [ :starts_on, today + 60 ], call.next_milestone(today + 10).to_a.first(2)
    assert_equal "CSBC › WEI", call.full_name

    call.update!(starts_on: today + 61)
    assert_equal [ today + 61, nil ], call.takes_place

    main.update!(kind: :journal)
    assert call.reload.kind_journal?
    assert_nil call.next_milestone(today + 70)

    main.destroy!
    refute RadarItem.exists?(call.id)
  end

  test "calls have one level and stay on the radar of their event" do
    user = users(:member)
    main = user.radar_items.create!(name: "CSBC")
    call = user.radar_items.create!(name: "WEI", parent: main)

    refute user.radar_items.new(name: "Trilha", parent: call).valid?
    refute users(:two).radar_items.new(name: "X", parent: main).valid?
    refute companies(:one).radar_items.new(name: "X", parent: main).valid?
    main.parent = user.radar_items.create!(name: "Outro")
    refute main.valid?
  end
end
