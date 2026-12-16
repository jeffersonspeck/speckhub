require "test_helper"

class ResearchImportTemplateTest < ActiveSupport::TestCase
  test "the downloadable template imports with the documented columns" do
    user = users(:member)
    file = Rack::Test::UploadedFile.new(Rails.root.join("public/modelos/modelo-importacao-pesquisas.csv"), "text/csv", original_filename: "modelo-importacao-pesquisas.csv")

    result = ResearchProjects::SpreadsheetImporter.new(user: user, file: file, defaults: {}).call

    assert_empty result.errors
    assert_equal 2, result.created
    submitted = user.research_projects.find_by!(title: "Uso de IA generativa no ensino de programação")
    assert_predicate submitted, :submitted?
    assert_equal Date.new(2026, 3, 15), submitted.submitted_on
    assert_equal "Simpósio Brasileiro de Informática na Educação", submitted.event_name
    assert_equal ["Bruno Lima", "Carla Dias"], submitted.research_contributors.order(:id).pluck(:name)
    published = user.research_projects.find_by!(title: "Revisão sobre metodologias ativas")
    assert_predicate published, :published?
    assert published.published_social_media?
    assert_match "Anais do WEI", published.citation
  end
end
