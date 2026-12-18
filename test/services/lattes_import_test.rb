require "test_helper"

require_relative "../support/lattes_sample_data"

class LattesParserTest < ActiveSupport::TestCase
  include LattesSampleData

  test "extracts the lattes id from links and bare ids" do
    assert_equal "5616674695113828", Lattes::Client.extract_id("https://busca-cv-lattes.cnpq.br/curriculo/5616674695113828")
    assert_equal "5616674695113828", Lattes::Client.extract_id("http://lattes.cnpq.br/5616674695113828")
    assert_equal "5616674695113828", Lattes::Client.extract_id(" 5616674695113828 ")
    assert_nil Lattes::Client.extract_id("lattes.cnpq.br/123")
  end

  test "turns every section into entries with a suggested destination" do
    parser = Lattes::Parser.new(lattes_sample_data)
    entries = parser.entries.index_by { |entry| entry["section"] }

    assert_equal "Pessoa de Teste", parser.profile["name"]
    assert_equal "2026-12-01", parser.profile["updated_on"]
    assert_equal %w[awards boards complementary education events experience productions projects supervisions], entries.keys.sort

    assert_equal "Mestrado em Ciência da Computação", entries["education"]["title"]
    assert_equal "curriculum:education", entries["education"]["suggested_destination"]
    assert_equal [{ "name" => "Orientadora Exemplo", "role" => "advisor" }], entries["education"]["members"]

    assert_equal "Professor — Faculdade Exemplo", entries["experience"]["title"]
    assert_equal "2023-03-01", entries["experience"]["started_on"]
    assert_nil entries["experience"]["ended_on"]

    assert_equal "research_project", entries["projects"]["suggested_destination"]
    assert_equal "archived", entries["projects"]["research_status"]

    production = entries["productions"]
    assert_equal "10.5753/cibse.2026.1", production["doi"]
    assert_equal "https://sol.sbc.org.br/artigo", production["url"]
    assert_equal "TESTE, P.; ANDRADE, S.", production["authors"]

    assert_equal "curriculum:examining_board", entries["boards"]["suggested_destination"]
    assert_equal %w[Aluno\ Um Aluna\ Dois SILVA,\ A.], entries["boards"]["members"].map { |person| person["name"] }
    assert_equal "curriculum:supervision", entries["supervisions"]["suggested_destination"]
    assert_equal "curriculum:award", entries["awards"]["suggested_destination"]
  end

  test "keys are stable between readings" do
    first = Lattes::Parser.new(lattes_sample_data).entries.map { |entry| entry["key"] }
    second = Lattes::Parser.new(lattes_sample_data).entries.map { |entry| entry["key"] }
    assert_equal first, second
    assert_equal first.uniq, first
  end
end

class LattesTitleMatcherTest < ActiveSupport::TestCase
  setup do
    @user = users(:one)
    @user.curriculum_items.create!(title: "Licenciatura em Letras — Português e Inglês", curriculum_item_type: curriculum_item_types(:education))
  end

  test "finds titles that differ only in accents, case and punctuation" do
    match = Lattes::TitleMatcher.new(@user).best_match("LICENCIATURA EM LETRAS - PORTUGUES E INGLES")
    assert_equal "CurriculumItem", match["type"]
    assert_operator match["score"], :>=, Lattes::TitleMatcher::LIKELY_SAME
  end

  test "ignores unrelated titles" do
    assert_nil Lattes::TitleMatcher.new(@user).best_match("Ontologias para educação personalizada")
  end
end

class LattesImporterTest < ActiveSupport::TestCase
  include LattesSampleData

  setup do
    @user = users(:one)
    @user.curriculum_items.create!(title: "Menção Honrosa", curriculum_item_type: curriculum_item_types(:award))
    @import = @user.lattes_imports.new(lattes_id: "5616674695113828")
    @import.refresh!(Lattes::Client::Response.new(lattes_id: @import.lattes_id, data: lattes_sample_data, failed_sections: []))
  end

  def entry(section)
    @import.entries.find { |item| item["section"] == section }
  end

  test "starts everything private and skips what already exists" do
    assert(@import.entries.all? { |item| item["visibility"] == "private_record" })
    assert_equal "skip", entry("awards")["destination"]
    assert entry("awards")["match"]
    assert_equal "curriculum:education", entry("education")["destination"]
  end

  test "imports each entry where the person chose and keeps it from being imported twice" do
    @import.assign_decisions(
      entry("boards")["key"] => { "destination" => "curriculum:examining_board", "visibility" => "public_record" },
      entry("productions")["key"] => { "destination" => "research_project", "visibility" => "private_record" },
      entry("events")["key"] => { "destination" => "skip" },
      entry("education")["key"] => { "destination" => "curriculum:nope" }
    )

    assert_difference -> { @user.curriculum_items.count } => 5, -> { @user.research_projects.count } => 2 do
      result = Lattes::Importer.new(@import).call
      assert_empty result.errors
      assert_equal 7, result.created
    end

    board = @user.curriculum_items.find_by!(title: "Automação de escritórios contábeis")
    assert_equal "examining_board", board.curriculum_item_type.code
    assert board.visibility_public_record?
    assert_equal ["Aluno Um", "Aluna Dois", "SILVA, A."], board.curriculum_item_members.ordered.map(&:name)

    article = @user.research_projects.find_by!(title: "The use of the iStar Framework for modeling tax compliance programs")
    assert article.published?
    assert article.visibility_private_record?
    assert_equal "10.5753/cibse.2026.1", article.doi
    assert_equal Date.new(2026, 1, 1), article.published_on

    assert_equal "curriculum:education", entry("education")["destination"], "an unknown destination keeps the previous choice"
    assert entry("boards")["result"]

    assert_no_difference -> { @user.curriculum_items.count + @user.research_projects.count } do
      assert_equal 0, Lattes::Importer.new(@import.reload).call.created
    end
  end

  test "reading again keeps decisions and results" do
    @import.assign_decisions(entry("events")["key"] => { "destination" => "skip", "visibility" => "followers_only" })
    Lattes::Importer.new(@import).call
    imported_key = entry("boards")["key"]

    @import.refresh!(Lattes::Client::Response.new(lattes_id: @import.lattes_id, data: lattes_sample_data, failed_sections: []))
    assert_equal "skip", entry("events")["destination"]
    assert_equal "followers_only", entry("events")["visibility"]
    assert @import.entries.find { |item| item["key"] == imported_key }["result"]
  end
end
