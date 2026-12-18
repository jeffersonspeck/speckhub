require "test_helper"

class DelphiStatementsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:admin)
    @research_project = @user.research_projects.create!(title: "Projeto Delphi")
    @study = @research_project.delphi_studies.create!(title: "Estudo com proposições editáveis")
    @round = @study.delphi_rounds.create!
    @statement = @round.delphi_statements.create!(body: "Texto original")
    sign_in @user
  end

  test "owner creates a statement with a title and internal notes" do
    assert_difference "DelphiStatement.count", 1 do
      post research_project_delphi_study_delphi_round_delphi_statements_url(@research_project, @study, @round), params: {
        delphi_statement: { title: "Infraestrutura", body: "A instituição possui infraestrutura adequada.", internal_notes: "Baseado na literatura de X" }
      }
    end

    statement = DelphiStatement.last
    assert_equal "Infraestrutura", statement.title
    assert_equal "A instituição possui infraestrutura adequada.", statement.body
    assert_equal "Baseado na literatura de X", statement.internal_notes
  end

  test "owner edits a statement's body and internal notes while it has no responses, and a log entry is kept" do
    assert_difference "DelphiStatementEdit.count", 1 do
      patch research_project_delphi_study_delphi_round_delphi_statement_url(@research_project, @study, @round, @statement), params: {
        delphi_statement: { body: "Texto revisado", internal_notes: "Lembrar de comparar com a literatura" }
      }
    end

    assert_redirected_to research_project_delphi_study_delphi_round_url(@research_project, @study, @round)
    @statement.reload
    assert_equal "Texto revisado", @statement.body
    assert_equal "Lembrar de comparar com a literatura", @statement.internal_notes

    edit = DelphiStatementEdit.last
    assert_equal @user, edit.user
    assert_equal "Texto original", edit.previous_body
    assert_equal "Texto revisado", edit.new_body
    assert_nil edit.previous_internal_notes
    assert_equal "Lembrar de comparar com a literatura", edit.new_internal_notes
  end

  test "editing with no actual change does not create a log entry" do
    assert_no_difference "DelphiStatementEdit.count" do
      patch research_project_delphi_study_delphi_round_delphi_statement_url(@research_project, @study, @round, @statement), params: {
        delphi_statement: { body: @statement.body, internal_notes: nil }
      }
    end
  end

  test "a statement can no longer be edited once it has a scored response" do
    participant = @study.delphi_participants.create!(name: "Especialista", email: "especialista@example.com")
    @round.open!
    DelphiResponse.create!(delphi_statement: @statement, delphi_participant: participant, score: 4)

    assert_not @statement.reload.editable?

    assert_no_difference "DelphiStatementEdit.count" do
      patch research_project_delphi_study_delphi_round_delphi_statement_url(@research_project, @study, @round, @statement), params: {
        delphi_statement: { body: "Tentativa de alterar depois de respondida" }
      }
    end

    assert_redirected_to research_project_delphi_study_delphi_round_url(@research_project, @study, @round)
    assert_equal "Texto original", @statement.reload.body
  end

  test "a statement can no longer be edited once the round is closed" do
    @round.open!
    @round.close!

    assert_not @statement.reload.editable?

    patch research_project_delphi_study_delphi_round_delphi_statement_url(@research_project, @study, @round, @statement), params: {
      delphi_statement: { body: "Tentativa de alterar rodada encerrada" }
    }

    assert_equal "Texto original", @statement.reload.body
  end

  test "the round show page renders a turbo stream with updated statement details" do
    participant = @study.delphi_participants.create!(name: "Especialista", email: "especialista2@example.com")
    @round.open!
    DelphiResponse.create!(delphi_statement: @statement, delphi_participant: participant, score: 5)

    get research_project_delphi_study_delphi_round_url(@research_project, @study, @round, format: :turbo_stream, live: 1)

    assert_response :success
    assert_match "delphi-round-statements", @response.body
    assert_match "delphi-round-progress", @response.body
  end
end
