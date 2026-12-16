require "test_helper"

class ResearchPortfoliosControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:member)
    sign_in @user
  end

  test "user creates a project and links own research to it" do
    assert_difference("ResearchPortfolio.count") do
      post research_portfolios_url, params: {
        research_portfolio: {
          name: "Observatório de Aprendizagem",
          description: "Pesquisas sobre práticas educacionais",
          status: "active",
          research_project_type_id: research_project_types(:postgraduate).id,
          started_on: Date.current
        }
      }
    end

    portfolio = ResearchPortfolio.order(:created_at).last
    assert_equal @user, portfolio.user
    assert_equal research_project_types(:postgraduate), portfolio.research_project_type

    get new_research_project_url
    assert_response :success
    assert_select "select[name='research_project[research_portfolio_id]'] option[value='#{portfolio.id}']", text: portfolio.name

    assert_difference("ResearchProject.count") do
      post research_projects_url, params: {
        research_project: {
          title: "Avaliação formativa",
          status: "researching",
          visibility: "private_record",
          research_portfolio_id: portfolio.id
        }
      }
    end

    assert_equal portfolio, ResearchProject.order(:created_at).last.research_portfolio
  end

  test "user cannot attach research to another user's project" do
    other_portfolio = ResearchPortfolio.create!(user: users(:two), name: "Projeto externo")
    research = ResearchProject.new(user: @user, title: "Pesquisa própria", research_portfolio: other_portfolio)

    refute research.valid?
    assert research.errors.of_kind?(:research_portfolio, :invalid)
  end

  test "project rejects an end date before its start" do
    portfolio = ResearchPortfolio.new(
      user: @user, name: "Cronologia inválida", started_on: Date.current, ended_on: Date.yesterday
    )

    refute portfolio.valid?
    assert portfolio.errors.of_kind?(:ended_on, :before_start)
  end

  test "user links and unlinks an existing research from inside the project" do
    portfolio = ResearchPortfolio.create!(user: @user, name: "Projeto integrador")
    research = @user.research_projects.create!(title: "Pesquisa dispon?vel")

    patch attach_research_research_portfolio_url(portfolio), params: { research_project_id: research.id }
    assert_redirected_to research_portfolio_url(portfolio)
    assert_equal portfolio, research.reload.research_portfolio
    get research_portfolio_url(portfolio)
    assert_response :success
    assert_select "[data-controller='autocomplete']"

    delete detach_research_research_portfolio_url(portfolio, research_project_id: research.id)
    assert_redirected_to research_portfolio_url(portfolio)
    assert_nil research.reload.research_portfolio
  end

  test "user manages linked research from the project form" do
    portfolio = ResearchPortfolio.create!(user: @user, name: "Projeto principal")
    other_portfolio = ResearchPortfolio.create!(user: @user, name: "Outro projeto")
    removed = @user.research_projects.create!(title: "Pesquisa removida", research_portfolio: portfolio)
    added = @user.research_projects.create!(title: "Pesquisa adicionada")
    moved = @user.research_projects.create!(title: "Pesquisa movida", research_portfolio: other_portfolio)
    foreign = users(:two).research_projects.create!(title: "Pesquisa de outra pessoa")

    get edit_research_portfolio_url(portfolio)

    assert_response :success
    assert_select "input[name='research_portfolio[research_project_ids][]'][value='#{removed.id}'][checked]"
    assert_select "input[name='research_portfolio[research_project_ids][]'][value='#{added.id}']"
    assert_select "input[name='research_portfolio[research_project_ids][]'][value='#{foreign.id}']", count: 0

    patch research_portfolio_url(portfolio), params: {
      research_portfolio: {
        name: portfolio.name,
        research_project_ids: [added.id, moved.id]
      }
    }

    assert_redirected_to research_portfolio_url(portfolio)
    assert_nil removed.reload.research_portfolio
    assert_equal portfolio, added.reload.research_portfolio
    assert_equal portfolio, moved.reload.research_portfolio
  end

  test "project accepts registered and external contributors that can be completed later" do
    assert_difference("ResearchContributor.count", 2) do
      post research_portfolios_url, params: {
        research_portfolio: {
          name: "Projeto colaborativo",
          research_project_type_id: research_project_types(:research).id,
          research_contributors_attributes: {
            "0" => { user_id: users(:two).id, contribution_role: "Revis?o" },
            "1" => { name: "Autora externa" }
          }
        }
      }
    end

    portfolio = ResearchPortfolio.order(:created_at).last
    registered = portfolio.research_contributors.find_by!(user: users(:two))
    external = portfolio.research_contributors.find_by!(user_id: nil)
    assert_equal users(:two).name, registered.name

    patch research_portfolio_url(portfolio), params: {
      research_portfolio: {
        research_contributors_attributes: {
          "0" => { id: external.id, name: external.name, email: "autora@example.com", company_id: companies(:one).id }
        }
      }
    }
    assert_equal "autora@example.com", external.reload.email
    assert_equal companies(:one), external.company

    get edit_research_portfolio_url(portfolio)
    assert_response :success
    assert_select "[data-controller='nested-form']"
  end

  test "research accepts structured contributors" do
    post research_projects_url, params: {
      research_project: {
        title: "Pesquisa colaborativa",
        research_contributors_attributes: {
          "0" => { name: "Pesquisadora convidada", orcid: "0000-0001-2345-6789" }
        }
      }
    }

    research = ResearchProject.order(:created_at).last
    assert_equal "Pesquisadora convidada", research.research_contributors.first.name
  end

  test "index lists both owned and accepted-collaboration portfolios" do
    owner = users(:one)
    owned = @user.research_portfolios.create!(name: "Portfólio próprio")
    shared = owner.research_portfolios.create!(name: "Portfólio compartilhado")
    shared.research_contributors.create!(user: @user).accept!
    pending_portfolio = owner.research_portfolios.create!(name: "Portfólio pendente")
    pending_portfolio.research_contributors.create!(user: @user)

    get research_portfolios_url

    assert_response :success
    assert_includes response.body, owned.name
    assert_includes response.body, shared.name
    assert_not_includes response.body, pending_portfolio.name
  end

  test "an accepted collaborator can view but not edit someone else's portfolio" do
    owner = users(:one)
    shared = owner.research_portfolios.create!(name: "Portfólio visível")
    shared.research_contributors.create!(user: @user).accept!

    get research_portfolio_url(shared)
    assert_response :success

    get edit_research_portfolio_url(shared)
    assert_response :not_found
  end
end
