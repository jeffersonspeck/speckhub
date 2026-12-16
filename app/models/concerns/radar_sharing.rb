# Public radar items are offered to everyone, who can bring a copy to their own radar.
# Notes and linked research never leave the radar they were written in.
module RadarSharing
  extend ActiveSupport::Concern

  SEARCH_POOL = 300
  # GREATEST skips the ones left blank.
  LAST_DATES = (%w[submission_on notification_on camera_ready_on starts_on ends_on].map { |date| "radar_items.#{date}" } +
    %w[starts_on ends_on].map { |date| "parents_radar_items.#{date}" }).join(", ").freeze

  included do
    scope :shared, -> { where(shared_publicly: true) }
  end

  class_methods do
    # What others made public and is neither over nor on the user's radar yet, closest first.
    def shared_suggestions_for(user, query: nil)
      items = shared.where.not(identity_key: on_radar_of(user).select(:identity_key)).left_joins(:parent)
        .where("COALESCE(GREATEST(#{LAST_DATES}), :today) >= :today", today: Date.current)
      if query.present?
        items = items.where("radar_items.name ILIKE :q OR radar_items.acronym ILIKE :q OR parents_radar_items.name ILIKE :q OR parents_radar_items.acronym ILIKE :q", q: "%#{sanitize_sql_like(query.strip)}%")
      end
      items.for_listing.order(created_at: :desc).limit(SEARCH_POOL).reject(&:finished?).uniq(&:identity_key)
        .sort_by { |item| [ item.next_milestone&.days || Float::INFINITY, item.full_name.downcase ] }
    end
  end
end
