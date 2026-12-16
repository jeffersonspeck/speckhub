require "test_helper"

class ResearchProjectTypeTest < ActiveSupport::TestCase
  test "the main project types are available" do
    assert_equal %w[research undergraduate postgraduate], ResearchProjectType.ordered.limit(3).pluck(:code)
  end

  test "a new portfolio defaults to research" do
    portfolio = ResearchPortfolio.create!(user: users(:member), name: "Projeto tipado")

    assert_equal research_project_types(:research), portfolio.research_project_type
  end

  test "inactive types are not offered as default" do
    research_project_types(:research).update!(active: false)

    assert_predicate ResearchProjectType.default_type, :active?
  end

  test "an inactive type cannot be assigned to a new portfolio" do
    project_type = research_project_types(:postgraduate)
    project_type.update!(active: false)
    portfolio = ResearchPortfolio.new(user: users(:member), name: "Projeto inv?lido", research_project_type: project_type)

    refute portfolio.valid?
    assert portfolio.errors.of_kind?(:research_project_type, :inactive)
  end
end
