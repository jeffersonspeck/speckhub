# Turns the dates of radar items into positions on the radar, one blip per upcoming date.
# The distance from the center depends only on the days left; the angle is derived from the
# item and the date, so a blip travels in a straight line towards the center, and is only
# shifted sideways when it would otherwise cover a closer one.
class RadarLayout
  # days left => fraction of the radius
  RINGS = { 7 => 0.28, 30 => 0.46, 90 => 0.64, 180 => 0.82, 365 => 1.0 }.freeze
  CENTER = 0.1
  # Percentages of the radar's width.
  RADIUS = 44.0
  MIN_GAP = 7.0
  GOLDEN_ANGLE = 137.508
  # Sends the dates of an item to different sides of the radar.
  ANGLES = { submission_on: 0, notification_on: 120, camera_ready_on: 180 }.tap { |angles| angles.default = 240 }.freeze

  Blip = Struct.new(:item, :milestone, :x, :y)

  # upcoming: [item, next milestone] pairs, closest first.
  attr_reader :blips, :upcoming, :undated, :finished

  def initialize(items, today: Date.current)
    items = items.to_a
    ahead, rest = items.map { |item| [item, item.next_milestone(today)] }.partition(&:last)
    @undated, @finished = rest.map(&:first).partition { |item| !item.dated? }
    @upcoming = ahead.sort_by { |item, milestone| [milestone.days, item.id] }
    @blips = []
    dates_of(items, today).sort_by { |item, milestone| [milestone.days, item.id] }.each { |item, milestone| @blips << place(item, milestone) }
  end

  def self.distance_for(days)
    from_days, from_distance = 0, CENTER
    RINGS.each do |to_days, to_distance|
      return from_distance + (to_distance - from_distance) * (days - from_days) / (to_days - from_days).to_f if days <= to_days

      from_days, from_distance = to_days, to_distance
    end
    1.0
  end

  private

  # Calls that take place during an event that is on this radar do not repeat its blip.
  def dates_of(items, today)
    ids = items.filter_map(&:id).to_set
    items.flat_map do |item|
      dates = item.upcoming_dates(today)
      dates = dates.select { |milestone| ANGLES.key?(milestone.field) } if item.inherits_dates? && ids.include?(item.parent_id)
      dates.map { |milestone| [item, milestone] }
    end
  end

  def place(item, milestone)
    radius = self.class.distance_for(milestone.days) * RADIUS
    base = item.id * GOLDEN_ANGLE + ANGLES[milestone.field]
    candidates = (0..36).flat_map { |step| [step * 5, step * -5] }.uniq.map { |shift| point(base + shift, radius) }
    x, y = candidates.find { |candidate| gap(candidate) >= MIN_GAP } || candidates.max_by { |candidate| gap(candidate) }
    Blip.new(item, milestone, x.round(2), y.round(2))
  end

  def point(degrees, radius)
    radians = degrees * Math::PI / 180
    [50 + radius * Math.cos(radians), 50 + radius * Math.sin(radians)]
  end

  def gap((x, y))
    @blips.map { |blip| Math.hypot(blip.x - x, blip.y - y) }.min || Float::INFINITY
  end
end
