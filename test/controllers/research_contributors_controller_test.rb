require "test_helper"

class ResearchContributorsControllerTest < ActionDispatch::IntegrationTest
  test "mine lists pending invitations and active collaborations separately" do
    project = users(:one).research_projects.create!(title: "Projeto pendente")
    pending_contributor = project.research_contributors.create!(user: users(:member))
    active_project = users(:one).research_projects.create!(title: "Projeto ativo")
    active_contributor = active_project.research_contributors.create!(user: users(:member))
    active_contributor.accept!

    sign_in users(:member)
    get mine_research_contributors_url

    assert_response :success
    assert_includes response.body, project.title
    assert_includes response.body, active_project.title
    assert_predicate pending_contributor.reload, :pending?
  end

  test "contributor accepts their own invitation" do
    project = users(:one).research_projects.create!(title: "Projeto para aceitar")
    contributor = project.research_contributors.create!(user: users(:member))

    sign_in users(:member)
    patch accept_research_contributor_url(contributor)

    assert_redirected_to mine_research_contributors_url
    assert_predicate contributor.reload, :accepted?
  end

  test "contributor declines their own invitation" do
    project = users(:one).research_projects.create!(title: "Projeto para recusar")
    contributor = project.research_contributors.create!(user: users(:member))

    sign_in users(:member)
    patch decline_research_contributor_url(contributor)

    assert_redirected_to mine_research_contributors_url
    assert_predicate contributor.reload, :declined?
  end

  test "contributor leaves an active collaboration" do
    project = users(:one).research_projects.create!(title: "Projeto para sair")
    contributor = project.research_contributors.create!(user: users(:member))
    contributor.accept!

    sign_in users(:member)

    assert_difference("ResearchContributor.count", -1) do
      delete research_contributor_url(contributor)
    end

    assert_redirected_to mine_research_contributors_url
  end

  test "another user cannot accept, decline, or remove someone else's contribution" do
    project = users(:one).research_projects.create!(title: "Projeto de outra pessoa")
    contributor = project.research_contributors.create!(user: users(:member))

    sign_in users(:two)
    patch accept_research_contributor_url(contributor)

    assert_redirected_to mine_research_contributors_url
    assert_predicate contributor.reload, :pending?
  end
end
