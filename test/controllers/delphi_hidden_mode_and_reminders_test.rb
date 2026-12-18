require "test_helper"

class DelphiHiddenModeAndRemindersTest < ActionDispatch::IntegrationTest
  include ActionMailer::TestHelper

  setup do
    @user = users(:admin)
    @research_project = @user.research_projects.create!(title: "Projeto Delphi")
    @study = @research_project.delphi_studies.create!(title: "Estudo de consenso", estimated_end_date: Date.new(2027, 3, 31))
    @round = @study.delphi_rounds.create!
    @statement = @round.delphi_statements.create!(body: "Proposição avaliada")
    @done = @study.delphi_participants.create!(name: "Ana Concluiu", email: "ana@example.com", status: :active, terms_accepted_at: Time.current, qualifications: "Docente")
    @started = @study.delphi_participants.create!(name: "Bruno Começou", email: "bruno@example.com", status: :active, terms_accepted_at: Time.current, qualifications: "Docente")
    @idle = @study.delphi_participants.create!(name: "Carla Pendente", email: "carla@example.com")
    @declined = @study.delphi_participants.create!(name: "Davi Recusou", email: "davi@example.com", status: :declined)
    @round.open!
    DelphiResponse.create!(delphi_statement: @statement, delphi_participant: @done, score: 5, comment: "Comentário secreto da Ana")
    @done.update!(last_finalized_round_id: @round.id, last_responded_at: Time.current)
    DelphiResponse.create!(delphi_statement: @statement, delphi_participant: @started, score: 2)
    ActionMailer::Base.deliveries.clear
    sign_in @user
  end

  def round_path
    research_project_delphi_study_delphi_round_path(@research_project, @study, @round)
  end

  test "reminds only who has not finished, with the deadline" do
    assert_equal [@started, @idle].map(&:id).sort, @round.pending_participants.pluck(:id).sort

    assert_emails 2 do
      post remind_pending_research_project_delphi_study_delphi_round_path(@research_project, @study, @round)
    end
    assert_redirected_to round_path
    assert_equal I18n.t("journey.research.delphi.reminders.sent", count: 2), flash[:notice]
    assert_equal 2, @round.reload.last_reminder_count
    assert @round.last_reminder_sent_at

    mails = ActionMailer::Base.deliveries.index_by { |mail| mail.to.first }
    assert_equal %w[bruno@example.com carla@example.com], mails.keys.sort
    assert_includes mails["carla@example.com"].text_part.body.to_s, "31/03/2027"
    assert_includes mails["bruno@example.com"].text_part.body.to_s, "já começou"
  end

  test "the round's own end date wins over the study's, and a round without any date sends no deadline" do
    @round.update!(estimated_end_date: Date.new(2027, 1, 15))
    post remind_pending_research_project_delphi_study_delphi_round_path(@research_project, @study, @round)
    assert_includes ActionMailer::Base.deliveries.last.text_part.body.to_s, "15/01/2027"

    ActionMailer::Base.deliveries.clear
    @round.update!(estimated_end_date: nil)
    @study.update!(estimated_end_date: nil)
    post remind_pending_research_project_delphi_study_delphi_round_path(@research_project, @study, @round)
    assert_not_includes ActionMailer::Base.deliveries.last.text_part.body.to_s, "fica aberta até"
  end

  test "a failed delivery is reported as such, not as everyone being done" do
    DelphiParticipantMailer.define_singleton_method(:round_reminder) { |*| raise "smtp down" }
    post remind_pending_research_project_delphi_study_delphi_round_path(@research_project, @study, @round)
    assert_equal I18n.t("journey.research.delphi.reminders.failed", count: 2), flash[:alert]
    assert_nil flash[:notice]
    assert_nil @round.reload.last_reminder_sent_at
  ensure
    DelphiParticipantMailer.singleton_class.send(:remove_method, :round_reminder)
  end

  test "no reminders outside an open round" do
    @round.close!
    assert_no_emails do
      post remind_pending_research_project_delphi_study_delphi_round_path(@research_project, @study, @round)
    end
    assert_equal I18n.t("journey.research.delphi.reminders.round_not_open"), flash[:alert]
  end

  test "after the reminder, Turbo following the redirect gets the whole page with the message" do
    post remind_pending_research_project_delphi_study_delphi_round_path(@research_project, @study, @round), as: :turbo_stream
    get round_path, headers: { "Accept" => "text/vnd.turbo-stream.html, text/html, application/xhtml+xml" }
    assert_response :success
    assert_match "<html", @response.body
    assert_match I18n.t("journey.research.delphi.reminders.sent", count: 2), @response.body
  end

  test "the live refresh keeps a pending message for the next page" do
    post remind_pending_research_project_delphi_study_delphi_round_path(@research_project, @study, @round)
    get research_project_delphi_study_delphi_round_path(@research_project, @study, @round, format: :turbo_stream, live: 1)
    assert_match "delphi-round-statements", @response.body
    get round_path
    assert_match I18n.t("journey.research.delphi.reminders.sent", count: 2), @response.body
  end

  test "the round page offers the reminder button" do
    get round_path
    assert_response :success
    assert_select "form[action=?]", remind_pending_research_project_delphi_study_delphi_round_path(@research_project, @study, @round)
  end

  test "open mode keeps showing answers live" do
    get round_path
    assert_match "Comentário secreto da Ana", @response.body
  end

  test "hidden mode keeps answers out of sight until the round closes" do
    @study.update!(hidden_from_researcher: true)

    get round_path
    assert_response :success
    assert_no_match "Comentário secreto da Ana", @response.body
    assert_match I18n.t("journey.research.delphi.hidden_mode.notice_title"), @response.body
    assert_match "Ana Concluiu", @response.body, "who finished is still shown"

    get research_project_delphi_study_path(@research_project, @study)
    assert_no_match "Comentário secreto da Ana", @response.body

    get research_project_delphi_study_delphi_participant_path(@research_project, @study, @done)
    assert_no_match "Comentário secreto da Ana", @response.body

    @round.close!
    get round_path
    assert_match "Comentário secreto da Ana", @response.body
  end

  test "hidden mode is chosen on creation and cannot be switched off after a round opened" do
    post research_project_delphi_studies_path(@research_project), params: { delphi_study: { title: "Novo estudo oculto", hidden_from_researcher: "true" } }
    assert DelphiStudy.find_by!(title: "Novo estudo oculto").hidden_from_researcher?

    post research_project_delphi_studies_path(@research_project), params: { delphi_study: { title: "Novo estudo aberto" } }
    assert_not DelphiStudy.find_by!(title: "Novo estudo aberto").hidden_from_researcher?

    @study.update!(hidden_from_researcher: true)
    assert_not @study.update(hidden_from_researcher: false)
    assert @study.reload.hidden_from_researcher?
  end

  test "the participant who finished sees a clear confirmation" do
    sign_out @user
    get delphi_participant_portal_path(@done.token)
    assert_response :success
    assert_match I18n.t("journey.research.delphi.portal.completed.title", number: @round.number), @response.body
    assert_no_match I18n.t("journey.research.delphi.portal.no_open_round"), @response.body
  end
end
