require "test_helper"

class ResearchContributorTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  setup { ActiveJob::Base.queue_adapter = :test }

  test "contributor linked to a registered user starts pending" do
    project = users(:one).research_projects.create!(title: "Projeto com colaborador cadastrado")

    contributor = project.research_contributors.create!(user: users(:member))

    assert_predicate contributor, :pending?
  end

  test "contributor added only by email starts accepted" do
    project = users(:one).research_projects.create!(title: "Projeto com colaborador externo")

    contributor = project.research_contributors.create!(name: "Convidado Externo", email: "externo@example.com")

    assert_predicate contributor, :accepted?
  end

  test "accept! and decline! update status" do
    project = users(:one).research_projects.create!(title: "Projeto para aceite")
    contributor = project.research_contributors.create!(user: users(:member))

    contributor.accept!
    assert_predicate contributor, :accepted?

    contributor.decline!
    assert_predicate contributor, :declined?
  end

  test "pending contributor notification sends the invitation_pending mailer" do
    project = users(:one).research_projects.create!(title: "Projeto com convite por e-mail")

    assert_difference("ActionMailer::Base.deliveries.size", 1) do
      perform_enqueued_jobs do
        project.research_contributors.create!(user: users(:member))
      end
    end

    assert_includes ActionMailer::Base.deliveries.last.subject, "Convite para colaborar"
  end

  test "unregistered contributor notification sends the added_notification mailer" do
    project = users(:one).research_projects.create!(title: "Projeto com aviso simples")

    assert_difference("ActionMailer::Base.deliveries.size", 1) do
      perform_enqueued_jobs do
        project.research_contributors.create!(name: "Convidado Externo", email: "externo@example.com")
      end
    end

    assert_includes ActionMailer::Base.deliveries.last.subject, "adicionado(a) como colaborador"
  end
end
