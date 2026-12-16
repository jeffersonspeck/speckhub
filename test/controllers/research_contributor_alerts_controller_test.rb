require "test_helper"

class ResearchContributorAlertsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @owner = users(:one)
    @project = @owner.research_projects.create!(title: "Pesquisa com equipe", visibility: :public_record)
    @external = @project.research_contributors.create!(name: "Ana", email: "ana@example.org")
    @pending = @project.research_contributors.create!(user: users(:member))
    @nameless = @project.research_contributors.create!(name: "Sem e-mail")
    @joined = @project.research_contributors.create!(user: users(:two))
    @joined.accept!
    ActionMailer::Base.deliveries.clear
  end

  def recipients = ActionMailer::Base.deliveries.flat_map(&:to).sort

  test "the owner alerts everyone who has not joined yet" do
    sign_in @owner
    get research_project_url(@project)
    assert_select "#contributors form[action='#{research_project_contributor_alert_path(@project)}']", 3

    post research_project_contributor_alert_url(@project)

    assert_equal ["ana@example.org", users(:member).email].sort, recipients
    mail = ActionMailer::Base.deliveries.find { |delivery| delivery.to == ["ana@example.org"] }
    assert_includes mail.text_part.decoded, "criando seu cadastro"
    assert_includes mail.text_part.decoded, @project.title
    follow_redirect!
    assert_select ".alert-success", text: /2 participantes/
  end

  test "a single participant can be alerted, unless they declined" do
    sign_in @owner
    post research_project_contributor_alert_url(@project), params: { contributor_id: @external.id }
    assert_equal ["ana@example.org"], recipients

    @pending.decline!
    post research_project_contributor_alert_url(@project), params: { contributor_id: @pending.id }
    assert_equal ["ana@example.org"], recipients
  end

  test "someone who already has an account is invited instead of asked to sign up" do
    contributor = @project.research_contributors.create!(name: "Outra", email: users(:no_company).email.upcase)
    ActionMailer::Base.deliveries.clear
    sign_in @owner
    post research_project_contributor_alert_url(@project), params: { contributor_id: contributor.id }

    assert_equal users(:no_company), contributor.reload.user
    assert_predicate contributor, :pending?
    assert_includes ActionMailer::Base.deliveries.sole.text_part.decoded, mine_research_contributors_url
  end

  test "works for projects and only for their owner" do
    portfolio = @owner.research_portfolios.create!(name: "Projeto")
    portfolio.research_contributors.create!(name: "Bia", email: "bia@example.org")
    ActionMailer::Base.deliveries.clear

    sign_in users(:two)
    get research_project_url(@project)
    assert_select "form[action='#{research_project_contributor_alert_path(@project)}']", 0
    post research_project_contributor_alert_url(@project)
    assert_response :not_found
    post research_portfolio_contributor_alert_url(portfolio)
    assert_response :not_found
    assert_empty recipients

    sign_in @owner
    get research_portfolio_url(portfolio)
    assert_response :success
    post research_portfolio_contributor_alert_url(portfolio)
    assert_equal ["bia@example.org"], recipients
  end
end
