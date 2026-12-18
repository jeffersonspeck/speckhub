module Lattes
  # Creates the curriculum items and research projects the person chose on the curation screen.
  # Each entry is saved on its own: one that fails does not stop the others.
  class Importer
    Result = Data.define(:created, :errors)

    def initialize(lattes_import)
      @import = lattes_import
      @user = lattes_import.user
      @types = LattesImport.curriculum_types.index_by(&:code)
    end

    def call
      created = 0
      errors = []

      @import.entries = Array(@import.entries).map do |entry|
        next entry if entry["result"] || entry["destination"].blank? || entry["destination"] == LattesImport::SKIP

        record = build(entry)
        if record&.save
          created += 1
          entry.merge("result" => { "type" => record.class.name, "id" => record.id, "at" => Time.current.iso8601 }).except("match")
        else
          errors << "#{entry["title"].to_s.truncate(80)}: #{record ? record.errors.full_messages.to_sentence : I18n.t("lattes_import.errors.invalid_destination")}"
          entry
        end
      end

      @import.imported_at = Time.current if created.positive?
      @import.save!
      Result.new(created:, errors:)
    end

    private

    def build(entry)
      destination = entry["destination"]
      return build_research_project(entry) if destination == LattesImport::RESEARCH_PROJECT

      type = @types[destination.to_s.delete_prefix(LattesImport::CURRICULUM_PREFIX)]
      build_curriculum_item(entry, type) if type
    end

    def build_curriculum_item(entry, type)
      members = Array(entry["members"]).each_with_index.map do |person, index|
        { name: person["name"], role: person["role"], position: index }
      end
      @user.curriculum_items.new(
        curriculum_item_type: type,
        title: entry["title"],
        issuer: entry["institution"],
        description: entry["description"],
        started_on: entry["started_on"],
        ended_on: entry["ended_on"],
        credential_url: entry["url"].presence || doi_url(entry["doi"]),
        visibility: entry["visibility"].presence || "private_record",
        curriculum_item_members_attributes: members.select { |person| person[:name].present? }
      )
    end

    def build_research_project(entry)
      status = entry["research_status"].presence_in(ResearchProject.statuses.keys) || "published"
      @user.research_projects.new(
        title: entry["title"],
        summary: entry["description"],
        authors: entry["authors"],
        status:,
        visibility: entry["visibility"].presence || "private_record",
        journal: entry["journal"],
        event_name: entry["event_name"],
        doi: entry["doi"],
        url: entry["url"],
        citation: entry["citation"],
        research_type: entry["research_type"].presence || entry["kind"],
        started_on: entry["started_on"],
        published_on: (entry["started_on"] if status == "published"),
        notes: I18n.t("lattes_import.imported_note", url: @import.lattes_url)
      )
    end

    def doi_url(doi)
      "https://doi.org/#{doi}" if doi.present?
    end
  end
end
