require "test_helper"

class DelphiRoundsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:admin)
    @research_project = @user.research_projects.create!(title: "Projeto Delphi")
    @study = @research_project.delphi_studies.create!(title: "Estudo com pré-teste")
    @round = @study.delphi_rounds.create!
    @statement = @round.delphi_statements.create!(body: "Proposição para pré-teste")
    sign_in @user
  end

  test "owner edits a round's instructions" do
    patch research_project_delphi_study_delphi_round_url(@research_project, @study, @round), params: {
      delphi_round: { instructions: "Avalie cada proposição considerando a viabilidade prática." }
    }

    assert_redirected_to research_project_delphi_study_delphi_round_url(@research_project, @study, @round)
    assert_equal "Avalie cada proposição considerando a viabilidade prática.", @round.reload.instructions

    get research_project_delphi_study_delphi_round_url(@research_project, @study, @round)
    assert_response :success
    assert_match "Avalie cada proposição considerando a viabilidade prática.", @response.body
  end

  test "owner gives a round a title, shown next to its number" do
    patch research_project_delphi_study_delphi_round_url(@research_project, @study, @round), params: {
      delphi_round: { title: "Levantamento inicial" }
    }

    assert_equal "Levantamento inicial", @round.reload.title

    get research_project_delphi_study_delphi_round_url(@research_project, @study, @round)
    assert_response :success
    assert_match "Levantamento inicial", @response.body
  end

  test "a new round can be created with a title" do
    assert_difference "DelphiRound.count", 1 do
      post research_project_delphi_study_delphi_rounds_url(@research_project, @study), params: {
        delphi_round: { title: "Rodada de ajuste fino" }
      }
    end

    assert_equal "Rodada de ajuste fino", DelphiRound.last.title
  end

  test "starting a pretest creates a hidden test participant and redirects to their portal, without sending an invitation email" do
    assert_difference "DelphiParticipant.count", 1 do
      assert_no_emails do
        post start_pretest_research_project_delphi_study_delphi_round_url(@research_project, @study, @round)
      end
    end

    participant = DelphiParticipant.last
    assert participant.test?
    assert_redirected_to delphi_participant_portal_url(participant.token)

    assert_not_includes @study.delphi_participants.real, participant
  end

  test "starting a pretest twice reuses the same test participant" do
    post start_pretest_research_project_delphi_study_delphi_round_url(@research_project, @study, @round)
    first_participant = DelphiParticipant.last

    assert_no_difference "DelphiParticipant.count" do
      post start_pretest_research_project_delphi_study_delphi_round_url(@research_project, @study, @round)
    end

    assert_equal first_participant, DelphiParticipant.last
  end

  test "starting a pretest issues a fresh link, even reusing an expired test participant" do
    post start_pretest_research_project_delphi_study_delphi_round_url(@research_project, @study, @round)
    participant = DelphiParticipant.last
    stale_token = participant.token
    participant.update!(invited_at: 2.hours.ago)

    post start_pretest_research_project_delphi_study_delphi_round_url(@research_project, @study, @round)
    participant.reload

    assert_not_equal stale_token, participant.token
    assert_not participant.pretest_expired?
    assert_redirected_to delphi_participant_portal_url(participant.token)
  end

  test "an open round shows who has responded and their individual answers, live" do
    participant = @study.delphi_participants.create!(name: "Especialista Visível", email: "especialista-visivel@example.com")
    @round.open!
    DelphiResponse.create!(delphi_statement: @statement, delphi_participant: participant, score: 4, comment: "Concordo parcialmente")
    participant.update!(last_finalized_round_id: @round.id)

    get research_project_delphi_study_delphi_round_url(@research_project, @study, @round)

    assert_response :success
    assert_select "#delphi-round-participant-responses" do
      assert_select "td", text: "Especialista Visível"
      assert_select ".badge", text: "Completo"
    end
    assert_select "#delphi-round-statements .list-group-item", text: /Especialista Visível.*Concordo parcialmente/m
  end

  test "resetting the pretest clears the test participant's responses, terms acceptance and qualifications" do
    post start_pretest_research_project_delphi_study_delphi_round_url(@research_project, @study, @round)
    participant = DelphiParticipant.last
    participant.update!(qualifications: "Pesquisador validando o instrumento", terms_accepted_at: Time.current)
    DelphiResponse.create!(delphi_statement: @statement, delphi_participant: participant, score: 3)

    assert_difference "DelphiResponse.count", -1 do
      delete reset_pretest_research_project_delphi_study_delphi_round_url(@research_project, @study, @round)
    end

    assert_redirected_to research_project_delphi_study_delphi_round_url(@research_project, @study, @round)
    participant.reload
    assert_not participant.terms_accepted?
    assert_nil participant.qualifications
  end
end
