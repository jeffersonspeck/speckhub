require "test_helper"
require "cgi"
require "csv"
require "tempfile"
require "zip"

class ResearchProjectsSpreadsheetImporterTest < ActiveSupport::TestCase
  HEADERS = [
    "Publicado Redes Sociais",
    "Após ANAIS, informar citação no formato padrão que está no site do GTIE",
    "Responsável pela submissão",
    "Coautor",
    "Status",
    "Tipo",
    "Data da submissão",
    "Título",
    "Nome do evento",
    "Site",
    "DATA DO EVENTO",
    "Observações"
  ].freeze

  VALUES = [
    "Sim",
    "SOBRENOME, Nome. Título. In: Evento, 2026.",
    "Ana Pesquisadora",
    "Bruno Coautor",
    "Aprovado",
    "Artigo completo",
    "15/03/2026",
    "Inteligência artificial na educação",
    "Simpósio Brasileiro de Informática na Educação",
    "https://example.org/evento",
    "20/10/2026",
    "Aguardando publicação nos anais"
  ].freeze

  test "imports the provided Portuguese CSV structure" do
    with_csv_upload do |file|
      result = importer(file).call

      assert_equal 1, result.created
      assert_equal 0, result.skipped
      assert_empty result.errors

      project = users(:member).research_projects.find_by!(title: VALUES[7])
      assert project.approved?
      assert project.published_social_media?
      assert project.visibility_private_record?
      assert_equal Date.new(2026, 3, 15), project.submitted_on
      assert_equal Date.new(2026, 10, 20), project.event_on
      assert_equal VALUES[1], project.citation
      assert_equal VALUES[2], project.submission_owner
      contributor = project.research_contributors.find_by!(name: VALUES[3])
      assert_equal contributor_roles(:coauthor), contributor.contributor_role
      assert_nil contributor.user_id
      assert_equal VALUES[5], project.research_type
      assert_equal VALUES[8], project.event_name
      assert_equal VALUES[9], project.event_url
      assert_equal VALUES[11], project.notes
      assert_equal [companies(:one)], project.research_institutions.map(&:company)
    end
  end

  test "imports the first sheet of an XLSX file" do
    with_xlsx_upload do |file|
      result = importer(file).call

      assert_equal 1, result.created
      assert_empty result.errors
      assert users(:member).research_projects.exists?(title: VALUES[7])
    end
  end

  test "skips duplicate spreadsheet rows" do
    with_csv_upload do |file|
      first = importer(file).call
      file.rewind
      second = importer(file).call

      assert_equal 1, first.created
      assert_equal 0, second.created
      assert_equal 1, second.skipped
    end
  end

  private

  def importer(file)
    ResearchProjects::SpreadsheetImporter.new(
      user: users(:member),
      file: file,
      defaults: { research_institutions_attributes: [{ company_id: companies(:one).id }], visibility: "private_record" }
    )
  end

  def with_csv_upload
    Tempfile.create(["research-projects", ".csv"]) do |tempfile|
      tempfile.write(CSV.generate(col_sep: ";") { |csv| csv << HEADERS; csv << VALUES })
      tempfile.rewind
      yield Rack::Test::UploadedFile.new(tempfile.path, "text/csv", original_filename: "pesquisas.csv")
    end
  end

  def with_xlsx_upload
    Tempfile.create(["research-projects", ".xlsx"]) do |tempfile|
      tempfile.close
      strings = HEADERS + VALUES
      shared_strings = %(<?xml version="1.0" encoding="UTF-8"?><sst xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">#{strings.map { |value| "<si><t>#{CGI.escapeHTML(value)}</t></si>" }.join}</sst>)
      rows = [HEADERS.each_index.to_a, VALUES.each_index.map { |index| index + HEADERS.length }]
      sheet_rows = rows.each_with_index.map do |indexes, row_index|
        cells = indexes.each_with_index.map do |string_index, column_index|
          column = (65 + column_index).chr
          %(<c r="#{column}#{row_index + 1}" t="s"><v>#{string_index}</v></c>)
        end.join
        %(<row r="#{row_index + 1}">#{cells}</row>)
      end.join
      sheet = %(<?xml version="1.0" encoding="UTF-8"?><worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main"><sheetData>#{sheet_rows}</sheetData></worksheet>)

      Zip::File.open(tempfile.path, create: true) do |archive|
        archive.get_output_stream("xl/sharedStrings.xml") { |stream| stream.write(shared_strings) }
        archive.get_output_stream("xl/worksheets/sheet1.xml") { |stream| stream.write(sheet) }
      end

      yield Rack::Test::UploadedFile.new(tempfile.path, "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", original_filename: "pesquisas.xlsx")
    end
  end
end
