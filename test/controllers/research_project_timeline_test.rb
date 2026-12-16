require "test_helper"

class ResearchProjectTimelineTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  setup do
    ActiveJob::Base.queue_adapter = :test
    @owner = users(:member)
    @collaborator = users(:two)
    @research_project = @owner.research_projects.create!(title: "Pesquisa colaborativa")
    @research_project.research_contributors.create!(user: @collaborator).accept!
    ActionMailer::Base.deliveries.clear
  end

  test "owner posts an update and the collaborator is notified by email" do
    sign_in @owner

    assert_difference("ResearchProjectUpdate.count") do
      assert_difference("ActionMailer::Base.deliveries.size", 1) do
        perform_enqueued_jobs do
          post research_project_updates_url(@research_project), params: {
            research_project_update: { body: "Primeira submissao enviada." }
          }
        end
      end
    end

    update = ResearchProjectUpdate.order(:created_at).last
    assert_redirected_to research_project_path(@research_project, anchor: "update-#{update.id}")
    assert_equal [@collaborator.email], ActionMailer::Base.deliveries.last.to
  end

  test "collaborator can view the project and comment, notifying the owner" do
    update = @research_project.research_project_updates.create!(user: @owner, body: "Atualizacao inicial")
    sign_in @collaborator

    get research_project_url(@research_project)
    assert_response :success
    assert_select "#update-#{update.id}"
    assert_select "details.timeline-comment-form[open]", count: 0

    assert_difference("ResearchProjectUpdateComment.count") do
      assert_difference("ActionMailer::Base.deliveries.size", 1) do
        perform_enqueued_jobs do
          post research_project_update_comments_url(@research_project, update), params: {
            research_project_update_comment: { body: "Obrigada pela atualizacao!" }
          }
        end
      end
    end

    assert_equal [@owner.email], ActionMailer::Base.deliveries.last.to
  end

  test "unrelated user cannot view the project" do
    sign_in users(:one)

    get research_project_url(@research_project)
    assert_response :not_found
  end

  test "unrelated user cannot post an update on the project" do
    sign_in users(:one)

    assert_no_difference("ResearchProjectUpdate.count") do
      post research_project_updates_url(@research_project), params: { research_project_update: { body: "Invasao" } }
    end
    assert_response :not_found
  end

  test "toggling status flips an update between pending and addressed" do
    update = @research_project.research_project_updates.create!(user: @owner, body: "Andamento")
    sign_in @owner

    patch toggle_status_research_project_update_url(@research_project, update)
    assert update.reload.addressed?

    patch toggle_status_research_project_update_url(@research_project, update)
    assert update.reload.pending?
  end

  test "author or project owner can edit an update's text, but other collaborators cannot" do
    update = @research_project.research_project_updates.create!(user: @owner, body: "Andamento original")
    sign_in @collaborator

    patch research_project_update_url(@research_project, update), params: { research_project_update: { body: "Tentativa indevida" } }
    assert_redirected_to painel_path
    assert_equal "Andamento original", update.reload.body

    sign_in @owner
    patch research_project_update_url(@research_project, update), params: { research_project_update: { body: "Andamento revisado" } }
    assert_redirected_to research_project_path(@research_project, anchor: "update-#{update.id}")
    assert_equal "Andamento revisado", update.reload.body
  end

  test "author or project owner can delete an update, but other collaborators cannot" do
    update = @research_project.research_project_updates.create!(user: @owner, body: "Andamento")
    sign_in @collaborator

    assert_no_difference("ResearchProjectUpdate.count") do
      delete research_project_update_url(@research_project, update)
    end
    assert_redirected_to painel_path

    sign_in @owner
    assert_difference("ResearchProjectUpdate.count", -1) do
      delete research_project_update_url(@research_project, update)
    end
  end

  test "collaborator can opt out of email notifications for this research" do
    contributor = @research_project.research_contributors.find_by!(user: @collaborator)
    sign_in @collaborator

    patch notification_preference_research_project_url(@research_project), params: { notify_by_email: "0" }
    assert_not contributor.reload.notify_by_email?

    sign_in @owner
    assert_no_difference("ActionMailer::Base.deliveries.size") do
      perform_enqueued_jobs do
        @research_project.research_project_updates.create!(user: @owner, body: "Nova atualizacao depois do opt-out")
      end
    end
  end

  test "any authenticated user can view a public research project but only participants can interact with it" do
    @research_project.update!(visibility: :public_record)
    update = @research_project.research_project_updates.create!(user: @owner, body: "Andamento publico")
    outsider = users(:one)
    sign_in outsider

    get research_project_url(@research_project)
    assert_response :success
    assert_select "#update-#{update.id}"
    assert_select "#new-update", count: 0
    assert_select "#notify_by_email_toggle", count: 0

    assert_no_difference("ResearchProjectUpdate.count") do
      post research_project_updates_url(@research_project), params: { research_project_update: { body: "Invasao" } }
    end
    assert_response :not_found
  end

  test "comments accept attachments" do
    update = @research_project.research_project_updates.create!(user: @owner, body: "Andamento")
    sign_in @owner

    file = Rack::Test::UploadedFile.new(StringIO.new("conteudo"), "text/plain", original_filename: "nota.txt")

    assert_difference("ResearchProjectUpdateComment.count") do
      post research_project_update_comments_url(@research_project, update), params: {
        research_project_update_comment: { body: "Segue anexo", attachments: [file] }
      }
    end

    comment = ResearchProjectUpdateComment.order(:created_at).last
    assert comment.attachments.attached?
  end

  test "author or project owner can edit a comment's text, but other collaborators cannot" do
    update = @research_project.research_project_updates.create!(user: @owner, body: "Andamento")
    comment = update.comments.create!(user: @owner, body: "Comentario original")
    sign_in @collaborator

    patch research_project_update_comment_url(@research_project, update, comment), params: { research_project_update_comment: { body: "Tentativa indevida" } }
    assert_redirected_to painel_path
    assert_equal "Comentario original", comment.reload.body

    sign_in @owner
    patch research_project_update_comment_url(@research_project, update, comment), params: { research_project_update_comment: { body: "Comentario revisado" } }
    assert_redirected_to research_project_path(@research_project, anchor: "comment-#{comment.id}")
    assert_equal "Comentario revisado", comment.reload.body
  end

  test "a comment can no longer be edited once the research is published" do
    @research_project.update!(status: :published)
    update = @research_project.research_project_updates.create!(user: @owner, body: "Andamento")
    comment = update.comments.create!(user: @owner, body: "Comentario original")
    sign_in @owner

    patch research_project_update_comment_url(@research_project, update, comment), params: { research_project_update_comment: { body: "Tentativa tardia" } }

    assert_redirected_to research_project_path(@research_project, anchor: "comment-#{comment.id}")
    assert_equal "Comentario original", comment.reload.body
  end

  test "each comment renders inside its own visual card" do
    update = @research_project.research_project_updates.create!(user: @owner, body: "Andamento")
    update.comments.create!(user: @owner, body: "Primeiro comentario")
    update.comments.create!(user: @collaborator, body: "Segundo comentario")
    sign_in @owner

    get research_project_url(@research_project)

    assert_response :success
    assert_select "##{"update-#{update.id}"} .timeline-comment", count: 2
  end

  test "not yet published research shows the general and publication planning tabs" do
    sign_in @owner

    get research_project_url(@research_project)

    assert_response :success
    assert_select "#researchProjectShowTabs"
    assert_select "#research-show-general-tab", text: "Dados gerais"
    assert_select "#research-show-publication-tab", text: "Planejamento de publicação"
  end

  test "published research keeps the original single-page layout without tabs" do
    @research_project.update!(status: :published)
    sign_in @owner

    get research_project_url(@research_project)

    assert_response :success
    assert_select "#researchProjectShowTabs", count: 0
  end

  test "published research no longer accepts new comments" do
    @research_project.update!(status: :published)
    update = @research_project.research_project_updates.create!(user: @owner, body: "Andamento")
    sign_in @collaborator

    get research_project_url(@research_project)
    assert_response :success
    assert_select "details.timeline-comment-form", count: 0

    assert_no_difference("ResearchProjectUpdateComment.count") do
      post research_project_update_comments_url(@research_project, update), params: {
        research_project_update_comment: { body: "Comentario tardio" }
      }
    end
    assert_redirected_to research_project_path(@research_project, anchor: "update-#{update.id}")
  end
end
