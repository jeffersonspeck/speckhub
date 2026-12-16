require "csv"
require "date"
require "nokogiri"
require "zip"

module ResearchProjects
  class SpreadsheetImporter
    class ImportError < StandardError; end

    HEADER_MAP = {
      "publicado redes sociais" => :published_social_media,
      "apos anais informar citacao no formato padrao que esta no site do gtie" => :citation,
      "responsavel pela submissao" => :submission_owner,
      "coautor" => :coauthor_names,
      "status" => :status,
      "tipo" => :research_type,
      "data da submissao" => :submitted_on,
      "titulo" => :title,
      "nome do evento" => :event_name,
      "site" => :event_url,
      "data do evento" => :event_on,
      "observacoes" => :notes,
      "published on social media" => :published_social_media,
      "proceedings citation" => :citation,
      "submission owner" => :submission_owner,
      "coauthor" => :coauthor_names,
      "coauthors" => :coauthor_names,
      "submission date" => :submitted_on,
      "title" => :title,
      "event name" => :event_name,
      "website" => :event_url,
      "event date" => :event_on,
      "notes" => :notes
    }.freeze

    STATUS_MAP = {
      "ideia" => :idea,
      "planejado" => :idea,
      "a fazer" => :idea,
      "em pesquisa" => :researching,
      "em andamento" => :researching,
      "pesquisando" => :researching,
      "em redacao" => :writing,
      "redacao" => :writing,
      "escrevendo" => :writing,
      "submetido" => :submitted,
      "submissao" => :submitted,
      "aprovado" => :approved,
      "aceito" => :approved,
      "publicado" => :published,
      "rejeitado" => :rejected,
      "recusado" => :rejected,
      "arquivado" => :archived,
      "cancelado" => :archived
    }.freeze

    Result = Data.define(:created, :skipped, :errors)

    def initialize(user:, file:, defaults: {})
      @user = user
      @file = file
      @defaults = defaults.to_h.compact_blank.symbolize_keys
    end

    def call
      rows = read_rows
      raise ImportError, "A planilha não possui linhas para importar." if rows.empty?

      created = 0
      skipped = 0
      errors = []

      rows.each_with_index do |row, index|
        attributes = attributes_for(row)
        if duplicate?(attributes)
          skipped += 1
          next
        end

        project = @user.research_projects.new(@defaults.merge(attributes))
        if project.save
          created += 1
        else
          errors << "Linha #{index + 2}: #{project.errors.full_messages.to_sentence}"
        end
      rescue ArgumentError => error
        errors << "Linha #{index + 2}: #{error.message}"
      end

      Result.new(created:, skipped:, errors:)
    end

    private

    def read_rows
      extension = File.extname(@file.original_filename.to_s).downcase
      case extension
      when ".csv"
        read_csv
      when ".xlsx"
        read_xlsx
      else
        raise ImportError, "Formato não suportado. Envie um arquivo CSV ou XLSX."
      end
    end

    def read_csv
      content = @file.read
      content = content.force_encoding("UTF-8")
      content = content.encode("UTF-8", "Windows-1252", invalid: :replace, undef: :replace) unless content.valid_encoding?
      table = CSV.parse(content, headers: true, col_sep: detect_separator(content), liberal_parsing: true)
      table.map { |row| normalized_row(row.to_h) }.reject { |row| row.values.all?(&:blank?) }
    rescue CSV::MalformedCSVError => error
      raise ImportError, "CSV inválido: #{error.message}"
    end

    def read_xlsx
      Zip::File.open(@file.path) do |archive|
        shared_strings = xlsx_shared_strings(archive)
        sheet = Nokogiri::XML(archive.read("xl/worksheets/sheet1.xml"))
        sheet.remove_namespaces!
        raw_rows = sheet.xpath("//sheetData/row").map do |row|
          row.xpath("./c").to_h do |cell|
            column = cell["r"].to_s[/[A-Z]+/]
            value = xlsx_cell_value(cell, shared_strings)
            [column, value]
          end
        end
        headers = raw_rows.shift || {}
        header_by_column = headers.transform_values { |value| normalize_header(value) }
        raw_rows.map do |row|
          normalized_row(row.to_h { |column, value| [header_by_column[column], value] })
        end.reject { |row| row.values.all?(&:blank?) }
      end
    rescue KeyError, Zip::Error, Nokogiri::XML::SyntaxError => error
      raise ImportError, "XLSX inválido: #{error.message}"
    end

    def xlsx_shared_strings(archive)
      entry = archive.find_entry("xl/sharedStrings.xml")
      return [] unless entry

      document = Nokogiri::XML(entry.get_input_stream.read)
      document.remove_namespaces!
      document.xpath("//si").map { |node| node.xpath(".//t").text }
    end

    def xlsx_cell_value(cell, shared_strings)
      return cell.xpath("./is/t").text if cell["t"] == "inlineStr"

      value = cell.at_xpath("./v")&.text
      return nil if value.nil?
      return shared_strings.fetch(value.to_i, "") if cell["t"] == "s"

      value
    end

    def normalized_row(row)
      row.each_with_object({}) do |(header, value), result|
        field = HEADER_MAP[normalize_header(header)]
        result[field] = value if field
      end
    end

    def normalize_header(value)
      I18n.transliterate(value.to_s.gsub("*", "")).downcase.gsub(/[^a-z0-9]+/, " ").strip
    end

    def attributes_for(row)
      title = row[:title].to_s.strip
      raise ArgumentError, "Título é obrigatório." if title.blank?

      {
        title: title,
        published_social_media: boolean_value(row[:published_social_media]),
        citation: clean_text(row[:citation]),
        submission_owner: clean_text(row[:submission_owner]),
        research_contributors_attributes: contributor_attributes(row[:coauthor_names]),
        status: status_value(row[:status]),
        research_type: clean_text(row[:research_type]),
        submitted_on: date_value(row[:submitted_on]),
        event_name: clean_text(row[:event_name]),
        event_url: clean_text(row[:event_url]),
        event_on: date_value(row[:event_on]),
        notes: clean_text(row[:notes])
      }.compact
    end

    def status_value(value)
      return :idea if value.blank?

      normalized = normalize_header(value)
      return STATUS_MAP[normalized] if STATUS_MAP.key?(normalized)
      return normalized if ResearchProject.statuses.key?(normalized)

      raise ArgumentError, "Status '#{value}' não reconhecido."
    end

    def boolean_value(value)
      %w[1 sim s yes y true x publicado].include?(normalize_header(value))
    end

    def date_value(value)
      return if value.blank?
      return Date.new(1899, 12, 30) + value.to_i if value.to_s.match?(/\A\d+(?:\.\d+)?\z/) && value.to_f > 1000

      begin
        Date.strptime(value.to_s.strip, "%d/%m/%Y")
      rescue Date::Error
        Date.parse(value.to_s)
      end
    rescue Date::Error
      raise ArgumentError, "Data '#{value}' inválida."
    end

    def clean_text(value)
      value.to_s.strip.presence
    end


    def contributor_attributes(value)
      value.to_s
        .split(/\r?\n|;|\|/)
        .map(&:strip)
        .reject(&:blank?)
        .uniq(&:downcase)
        .map { |name| { name: name, contributor_role_id: ContributorRole.find_by!(code: "coauthor").id } }
    end

    def duplicate?(attributes)
      @user.research_projects.exists?(
        title: attributes[:title],
        event_name: attributes[:event_name],
        submitted_on: attributes[:submitted_on]
      )
    end

    def detect_separator(content)
      content.lines.first.to_s.count(";") > content.lines.first.to_s.count(",") ? ";" : ","
    end
  end
end
