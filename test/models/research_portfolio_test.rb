require "test_helper"

class ResearchPortfolioTest < ActiveSupport::TestCase
  test "owned_or_contributed_by only counts accepted contributors" do
    portfolio = users(:one).research_portfolios.create!(name: "Portfólio compartilhado")
    contributor = portfolio.research_contributors.create!(user: users(:member))

    assert_not_includes ResearchPortfolio.owned_or_contributed_by(users(:member)), portfolio

    contributor.accept!

    assert_includes ResearchPortfolio.owned_or_contributed_by(users(:member)), portfolio
  end
end
