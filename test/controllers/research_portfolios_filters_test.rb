require "test_helper"

class ResearchPortfoliosFiltersTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:member)
    @active = @user.research_portfolios.create!(name: "Doutorado em andamento", status: :active, research_project_type: ResearchProjectType.default_type)
    @done = @user.research_portfolios.create!(name: "Mestrado concluído", status: :completed, research_project_type: ResearchProjectType.default_type)
    sign_in @user
  end

  test "status lives in the search bar, without the old buttons" do
    get research_portfolios_url, params: { status: "active" }

    assert_response :success
    assert_select ".research-search-bar select#status option[value='active'][selected]"
    assert_select "a[href*='status=']", false
    assert_select "h2 a", text: @active.name
    assert_select "h2 a", text: @done.name, count: 0
  end

  test "remembers the last filters and forgets them on clear" do
    get research_portfolios_url, params: { q: "Mestrado", status: "all", ownership: "mine", author: "" }
    assert_select "h2 a", text: @done.name
    assert_select "h2 a", text: @active.name, count: 0
    assert_select ".research-search-count", "1"

    get research_portfolios_url
    assert_redirected_to research_portfolios_path(q: "Mestrado", status: "all", ownership: "mine")

    get research_portfolios_url(clear: 1)
    assert_select "h2 a", text: @active.name
    get research_portfolios_url
    assert_response :success
  end

  test "ownership filter separates the person's projects from collaborations" do
    get research_portfolios_url, params: { ownership: "shared" }

    assert_select "h2 a", text: @active.name, count: 0
  end
end
