module LattesImportsHelper
  SECTION_ICONS = {
    "education" => "fa-graduation-cap",
    "complementary" => "fa-book-open",
    "experience" => "fa-briefcase",
    "projects" => "fa-diagram-project",
    "productions" => "fa-file-lines",
    "boards" => "fa-people-group",
    "supervisions" => "fa-chalkboard-user",
    "events" => "fa-calendar-check",
    "awards" => "fa-trophy"
  }.freeze

  def lattes_section_icon(section)
    SECTION_ICONS.fetch(section, "fa-circle")
  end

  # The Speck Hub page of something an entry points to (its match or what it was imported as).
  def lattes_record_path(reference)
    return if reference.blank?

    case reference["type"]
    when "CurriculumItem" then curriculum_item_path(reference["id"])
    when "ResearchProject" then research_project_path(reference["id"])
    end
  end

  def lattes_entry_period(entry)
    first = entry["started_on"]&.first(4)
    last = entry["ended_on"]&.first(4)
    return "#{first} – #{t('lattes_import.curation.ongoing')}" if first.present? && last.blank?
    return first.to_s if last == first || last.blank?

    [first, last].compact.join(" – ")
  end
end
