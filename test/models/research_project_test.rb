require "test_helper"

class ResearchProjectTest < ActiveSupport::TestCase
  test "owned_or_contributed_by only counts accepted contributors" do
    project = users(:one).research_projects.create!(title: "Projeto compartilhado")
    contributor = project.research_contributors.create!(user: users(:member))

    assert_not_includes ResearchProject.owned_or_contributed_by(users(:member)), project

    contributor.accept!

    assert_includes ResearchProject.owned_or_contributed_by(users(:member)), project
  end

  test "notifiable_users excludes pending contributors" do
    project = users(:one).research_projects.create!(title: "Projeto com notificação", notify_by_email: false)
    contributor = project.research_contributors.create!(user: users(:member), notify_by_email: true)

    assert_not_includes project.notifiable_users, users(:member)

    contributor.accept!

    assert_includes project.notifiable_users, users(:member)
  end
end
