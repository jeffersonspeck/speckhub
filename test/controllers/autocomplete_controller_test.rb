require "test_helper"

class AutocompleteControllerTest < ActionDispatch::IntegrationTest
  test "institution owner searches users remotely and linked users are excluded" do
    sign_in users(:one)
    post select_company_url, params: { company_id: companies(:one).id }

    get autocomplete_url(resource: "users"), params: { q: "Sem Empresa" }, as: :json

    assert_response :success
    payload = JSON.parse(response.body).fetch("results")
    assert_equal [users(:no_company).id], payload.pluck("id")

    get autocomplete_url(resource: "users"), params: { q: users(:member).name }, as: :json
    assert_empty JSON.parse(response.body).fetch("results")
  end

  test "company autocomplete only exposes institutions accessible to a regular user" do
    sign_in users(:member)

    get autocomplete_url(resource: "companies"), params: { q: "Empresa" }, as: :json

    assert_response :success
    assert_equal [companies(:one).id], JSON.parse(response.body).fetch("results").pluck("id")
  end

  test "research autocomplete finds any active institution regardless of membership" do
    sign_in users(:member)

    get autocomplete_url(resource: "companies"), params: { context: "research", q: companies(:two).name }, as: :json

    assert_response :success
    assert_equal [companies(:two).id], JSON.parse(response.body).fetch("results").pluck("id")
  end

  test "relationship autocomplete searches active institutions for an owner" do
    sign_in users(:one)
    post select_company_url, params: { company_id: companies(:one).id }

    get autocomplete_url(resource: "companies"), params: { context: "relationship", q: companies(:two).name }, as: :json

    assert_equal [companies(:two).id], JSON.parse(response.body).fetch("results").pluck("id")
  end

  test "member invitation form uses autocomplete instead of a user select" do
    sign_in users(:one)
    post select_company_url, params: { company_id: companies(:one).id }

    get new_company_user_url

    assert_response :success
    assert_select "[data-controller='autocomplete']"
    assert_select "select[name='company_user[user_id]']", count: 0
  end

  test "contributors autocomplete searches registered users without an institution context" do
    sign_in users(:no_company)

    get autocomplete_url(resource: "users"), params: { context: "contributors", q: users(:two).email }, as: :json

    assert_response :success
    result = JSON.parse(response.body).fetch("results").first
    assert_equal users(:two).id, result["id"]
    assert_not_equal users(:two).email, result["secondary"]
    assert_equal users(:two).anonymized_email, result["secondary"]
  end

  test "project research autocomplete only returns the current user's eligible research" do
    user = users(:member)
    portfolio = ResearchPortfolio.create!(user: user, name: "Projeto alvo")
    available = user.research_projects.create!(title: "Pesquisa dispon?vel")
    user.research_projects.create!(title: "Pesquisa j? vinculada", research_portfolio: portfolio)
    users(:two).research_projects.create!(title: "Pesquisa de outra pessoa")
    sign_in user

    get autocomplete_url(resource: "research_projects"), params: { research_portfolio_id: portfolio.id, q: "Pesquisa" }, as: :json

    assert_response :success
    assert_equal [available.id], JSON.parse(response.body).fetch("results").pluck("id")
  end
end
