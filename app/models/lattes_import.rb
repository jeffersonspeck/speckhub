# One Lattes CV brought in by a person, with what they decided for each of its entries.
# Entries live in a JSON column: each one is what Lattes says (title, dates, institution...) plus
# "destination", "visibility", "match" (closest title already on Speck Hub) and, once imported, "result".
class LattesImport < ApplicationRecord
  SKIP = "skip".freeze
  RESEARCH_PROJECT = "research_project".freeze
  CURRICULUM_PREFIX = "curriculum:".freeze
  EXCLUDED_CURRICULUM_TYPES = %w[system_certificate].freeze

  belongs_to :user

  validates :lattes_id, presence: true, format: { with: /\A\d{16}\z/ }, uniqueness: { scope: :user_id }

  scope :recent_first, -> { order(updated_at: :desc) }

  def self.curriculum_types
    CurriculumItemType.active.ordered.where.not(code: EXCLUDED_CURRICULUM_TYPES)
  end

  # Every place an entry can go, as [label, value] for options_for_select.
  def self.destination_options
    [[I18n.t("lattes_import.destinations.skip"), SKIP],
     [I18n.t("lattes_import.destinations.research_project"), RESEARCH_PROJECT]] +
      curriculum_types.map { |type| [I18n.t("lattes_import.destinations.curriculum", type: type.name), "#{CURRICULUM_PREFIX}#{type.code}"] }
  end

  def self.valid_destination?(value)
    value == SKIP || value == RESEARCH_PROJECT ||
      (value.to_s.start_with?(CURRICULUM_PREFIX) && curriculum_types.exists?(code: value.delete_prefix(CURRICULUM_PREFIX)))
  end

  def lattes_url
    "https://lattes.cnpq.br/#{lattes_id}"
  end

  # Reads the CV again. Decisions and results already made for an entry are kept by its key.
  def refresh!(response)
    parser = Lattes::Parser.new(response.data)
    matcher = Lattes::TitleMatcher.new(user)
    previous = Array(entries).index_by { |entry| entry["key"] }
    known_destinations = self.class.destination_options.map(&:last)

    self.entries = parser.entries.map do |fresh|
      kept = previous[fresh["key"]] || {}
      fresh["match"] = kept["result"] ? nil : matcher.best_match(fresh["title"])
      fresh["result"] = kept["result"] if kept["result"]
      fresh["visibility"] = kept["visibility"] || "private_record"
      fresh["destination"] = kept["destination"] || default_destination_for(fresh)
      fresh["destination"] = SKIP unless known_destinations.include?(fresh["destination"])
      fresh.compact
    end

    profile = parser.profile
    self.person_name = profile["name"].presence || person_name
    self.lattes_updated_on = profile["updated_on"]
    self.fetched_at = Time.current
    save!
  end

  def entries_by_section
    Array(entries).group_by { |entry| entry["section"] }.sort_by { |section, _| Lattes::Parser::SECTIONS.index(section) || 99 }
  end

  def pending_entries
    Array(entries).reject { |entry| entry["result"] }
  end

  def imported_entries
    Array(entries).select { |entry| entry["result"] }
  end

  # Stores what the person chose on the curation screen, without importing anything.
  def assign_decisions(decisions)
    decisions = decisions.to_h.stringify_keys
    self.entries = Array(entries).map do |entry|
      choice = decisions[entry["key"]]
      next entry if choice.blank? || entry["result"]

      choice = choice.to_h.stringify_keys
      entry = entry.dup
      entry["destination"] = choice["destination"] if self.class.valid_destination?(choice["destination"])
      entry["visibility"] = choice["visibility"] if CurriculumItem.visibilities.key?(choice["visibility"])
      entry
    end
  end

  private

  def default_destination_for(entry)
    return SKIP if entry["match"] && entry["match"]["score"].to_f >= Lattes::TitleMatcher::LIKELY_SAME

    entry["suggested_destination"]
  end
end
