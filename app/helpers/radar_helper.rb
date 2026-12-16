module RadarHelper
  RADAR_ICONS = { "event" => "fa-calendar-days", "journal" => "fa-book-open" }.freeze

  RADAR_DATE_ICONS = {
    "submission" => "fa-paper-plane", "notification" => "fa-bullhorn", "camera_ready" => "fa-file-circle-check", "event" => "fa-location-dot", "publication" => "fa-book-open"
  }.freeze

  def radar_icon(item)
    RADAR_ICONS.fetch(item.kind, "fa-calendar-days")
  end

  # Inside an institution's area items open there; anywhere else, on the personal pages.
  def radar_entry_path(item)
    institutional = controller_name == "company_radar_items" || (item.company_id && current_user.global_read_access?)
    institutional ? company_radar_item_path(item.company_id, item) : radar_item_path(item)
  end

  def radar_list_path(filters = {})
    @company ? company_radar_items_path(@company, filters) : radar_items_path(filters)
  end

  def radar_summary(item)
    [ t("radar.kinds.#{item.kind}"), item.impact, (item.company.name if item.company && !@company) ].compact_blank.join(" · ")
  end

  # A blob that failed validation is not stored yet, so it has no URL.
  def radar_image?(item)
    item.image.attached? && item.image.blob.persisted?
  end

  # A call without an image of its own shows the one of its event or journal.
  def radar_image(item)
    source = [ item, item.parent ].compact.find { |candidate| radar_image?(candidate) }
    source&.image
  end

  def radar_countdown(milestone)
    return t("radar.countdown.ongoing") if milestone.field == :ongoing

    t("radar.countdown.days", count: milestone.days)
  end

  # "de 10/10/2027 a 12/10/2027", for events only.
  def radar_event_period(item)
    from, to = item.takes_place
    return unless item.kind_event? && (from || to)
    return t("radar.period.until", date: l(to)) if from.nil?
    return t("radar.period.on", date: l(from)) if to.nil? || to == from

    t("radar.period.range", from: l(from), to: l(to))
  end

  # One line for each date still ahead, the next one first.
  def radar_date_lines(item)
    lines = item.upcoming_dates.map { |milestone| radar_date_line(item, milestone) }
    lines.presence || [ radar_event_period(item)&.then { |period| t("radar.period.event", period: period) } ].compact
  end

  def radar_date_line(item, milestone)
    return t("radar.period.event", period: radar_event_period(item)) if radar_date_type(item, milestone) == "event"

    "#{t("radar.milestones.#{milestone.field}")} #{l(milestone.date)}"
  end

  # submission, notification, camera_ready, event or publication
  def radar_date_type(item, milestone)
    case milestone.field
    when :submission_on then "submission"
    when :notification_on then "notification"
    when :camera_ready_on then "camera_ready"
    else item.kind_event? ? "event" : "publication"
    end
  end

  def radar_date_text(item, milestone)
    radar_date_type(item, milestone) == "event" ? radar_event_period(item).upcase_first : l(milestone.date)
  end

  def radar_urgency(milestone)
    return "is-urgent" if milestone.days <= 7

    "is-near" if milestone.days <= 30
  end
end
