require "test_helper"

class DelphiResponsesControllerTest < ActionDispatch::IntegrationTest
  setup do
    owner = users(:one)
    @research_project = owner.research_projects.create!(title: "Projeto Delphi")
    @study = @research_project.delphi_studies.create!(title: "Estudo público", scale_min: 1, scale_max: 5)
    @participant = @study.delphi_participants.create!(
      name: "Convidado", email: "convidado@example.com",
      qualifications: "Mestre em Educação, 10 anos de docência na área", terms_accepted_at: Time.current
    )
    @round = @study.delphi_rounds.create!
    @statement = @round.delphi_statements.create!(body: "Proposição pública")
    @round.open!
  end

  test "guest participant views the open round and submits a response without signing in" do
    get delphi_participant_portal_url(@participant.token)
    assert_response :success
    assert_select "form"

    assert_difference "DelphiResponse.count", 1 do
      patch delphi_participant_portal_url(@participant.token), params: {
        responses: { @statement.id.to_s => { score: "4", comment: "Concordo parcialmente" } }
      }
    end

    assert_redirected_to delphi_participant_portal_url(@participant.token)
    response_record = @statement.delphi_responses.find_by(delphi_participant: @participant)
    assert_equal 4, response_record.score
    assert @participant.reload.active?
  end

  test "each scale option shows its configured legend, when the study has one" do
    @study.update!(scale_legends: { "1" => "Discordo totalmente", "5" => "Concordo totalmente" })

    get delphi_participant_portal_url(@participant.token)

    assert_response :success
    assert_select "label.form-check-label", text: /1\s*Discordo totalmente/
    assert_select "label.form-check-label", text: /5\s*Concordo totalmente/
  end

  test "the round's custom judgment question replaces the default rate prompt" do
    @round.update!(judgment_question: "Você concorda que esta competência é essencial?")

    get delphi_participant_portal_url(@participant.token)

    assert_response :success
    assert_match "Você concorda que esta competência é essencial?", @response.body
    assert_no_match I18n.t("journey.research.delphi.portal.rate_prompt"), @response.body
  end

  test "without a custom judgment question, the round falls back to the default rate prompt" do
    get delphi_participant_portal_url(@participant.token)

    assert_response :success
    assert_match I18n.t("journey.research.delphi.portal.rate_prompt"), @response.body
  end

  test "each statement renders in its own card, titled or falling back to a numbered label" do
    @round.delphi_statements.create!(body: "Proposição com título próprio", title: "Infraestrutura")

    get delphi_participant_portal_url(@participant.token)

    assert_response :success
    assert_select "section.journey-panel", count: 2
    assert_select "h2", text: "Infraestrutura"
    assert_select "h2", text: "Proposição 1"
    assert_match "Proposição com título próprio", @response.body
  end

  test "internal notes on a statement are never shown to the participant" do
    @statement.update!(internal_notes: "Lembrar de citar o autor original na discussão")

    get delphi_participant_portal_url(@participant.token)

    assert_response :success
    assert_no_match(/Lembrar de citar o autor original/, @response.body)
  end

  test "declining stops the participant from being asked to respond again" do
    patch decline_delphi_participant_portal_url(@participant.token)

    assert @participant.reload.declined?
  end

  test "a participant who has not accepted the terms sees the acceptance gate instead of the round" do
    pending_participant = @study.delphi_participants.create!(name: "Pendente", email: "pendente@example.com")

    get delphi_participant_portal_url(pending_participant.token)

    assert_response :success
    assert_select "form[action=?]", accept_delphi_participant_portal_path(pending_participant.token)
    assert_no_match(/Proposição pública/, @response.body)
    assert_select "form[action=?]", decline_delphi_participant_portal_path(pending_participant.token)
    assert_match "Não desejo participar deste estudo", @response.body
  end

  test "the acceptance gate shows the study's own custom consent terms when set" do
    @study.update!(consent_terms: "<p>Termo de consentimento exclusivo deste estudo.</p>")
    pending_participant = @study.delphi_participants.create!(name: "Pendente", email: "pendente@example.com")

    get delphi_participant_portal_url(pending_participant.token)

    assert_response :success
    assert_match "Termo de consentimento exclusivo deste estudo.", @response.body
    assert_no_match(/#{Regexp.escape(I18n.t("journey.research.delphi.portal.terms_body"))}/, @response.body)
  end

  test "the acceptance gate falls back to the generic consent text when the study has none set" do
    pending_participant = @study.delphi_participants.create!(name: "Pendente", email: "pendente@example.com")

    get delphi_participant_portal_url(pending_participant.token)

    assert_response :success
    assert_match I18n.t("journey.research.delphi.portal.terms_body"), @response.body
  end

  test "accepting the terms without describing qualifications is rejected" do
    pending_participant = @study.delphi_participants.create!(name: "Pendente", email: "pendente@example.com")

    patch accept_delphi_participant_portal_url(pending_participant.token), params: { delphi_participant: { qualifications: "" } }

    assert_redirected_to delphi_participant_portal_url(pending_participant.token)
    assert_not pending_participant.reload.terms_accepted?
  end

  test "accepting the terms with qualifications unlocks the round" do
    pending_participant = @study.delphi_participants.create!(name: "Pendente", email: "pendente@example.com")

    patch accept_delphi_participant_portal_url(pending_participant.token), params: {
      delphi_participant: { qualifications: "Doutora em Administração, 15 anos de experiência no setor" }
    }

    assert pending_participant.reload.terms_accepted?
    assert_equal "Doutora em Administração, 15 anos de experiência no setor", pending_participant.qualifications

    get delphi_participant_portal_url(pending_participant.token)
    assert_match "Proposição pública", @response.body
  end

  test "submitting responses before accepting the terms is rejected" do
    pending_participant = @study.delphi_participants.create!(name: "Pendente", email: "pendente@example.com")

    assert_no_difference "DelphiResponse.count" do
      patch delphi_participant_portal_url(pending_participant.token), params: {
        responses: { @statement.id.to_s => { score: "3" } }
      }
    end
    assert_not pending_participant.reload.active?
  end

  test "the pretest participant can preview and submit to a round still in draft, repeatedly, unlike a real participant" do
    draft_study = @research_project.delphi_studies.create!(title: "Estudo ainda em preparação", scale_min: 1, scale_max: 5)
    draft_round = draft_study.delphi_rounds.create!
    draft_statement = draft_round.delphi_statements.create!(body: "Proposição ainda em preparação")
    pretest_participant = draft_study.delphi_participants.create!(name: "Pré-teste", email: "pre-teste@example.com", test: true)
    real_participant = draft_study.delphi_participants.create!(name: "Especialista Real", email: "especialista-real@example.com")

    get delphi_participant_portal_url(pretest_participant.token)
    assert_response :success
    assert_no_match(/Proposição ainda em preparação/, @response.body)
    assert_no_match(/Já tem ou quer criar uma conta no portal/, @response.body)
    assert_no_match(/Não desejo participar deste estudo/, @response.body)

    patch accept_delphi_participant_portal_url(pretest_participant.token), params: {
      delphi_participant: { qualifications: "Pesquisador validando o instrumento" }
    }
    assert pretest_participant.reload.terms_accepted?

    get delphi_participant_portal_url(pretest_participant.token)
    assert_match draft_statement.body, @response.body

    patch delphi_participant_portal_url(pretest_participant.token), params: {
      responses: { draft_statement.id.to_s => { score: "2" } }
    }
    assert_equal 2, draft_statement.delphi_responses.find_by(delphi_participant: pretest_participant).score

    patch delphi_participant_portal_url(pretest_participant.token), params: {
      responses: { draft_statement.id.to_s => { score: "5" } }
    }
    assert_equal 5, draft_statement.reload.delphi_responses.find_by(delphi_participant: pretest_participant).score

    get delphi_participant_portal_url(real_participant.token)
    assert_no_match(/Proposição ainda em preparação/, @response.body)
  end

  test "a pretest link older than 1 hour is treated as expired" do
    pretest_participant = @study.delphi_participants.create!(
      name: "Pré-teste", email: "pre-teste-expirado@example.com", test: true, invited_at: 2.hours.ago
    )

    get delphi_participant_portal_url(pretest_participant.token)

    assert_response :not_found
    assert_select "h1", "Link de teste expirado"
  end

  test "a real participant's invite link does not expire like a pretest link" do
    old_participant = @study.delphi_participants.create!(
      name: "Convidado antigo", email: "convidado-antigo@example.com", invited_at: 2.hours.ago
    )

    get delphi_participant_portal_url(old_participant.token)

    assert_response :success
  end

  test "saving a draft persists partial answers without requiring every statement to be scored" do
    second_statement = @round.delphi_statements.create!(body: "Segunda proposição")

    assert_difference "DelphiResponse.count", 1 do
      patch delphi_participant_portal_url(@participant.token), params: {
        mode: "draft",
        responses: { @statement.id.to_s => { score: "3", comment: "Ainda pensando na segunda" } }
      }
    end

    assert_redirected_to delphi_participant_portal_url(@participant.token)
    assert_equal "Rascunho salvo. Você pode continuar de onde parou quando quiser — nada foi perdido.", flash[:notice]
    assert_equal 3, @statement.delphi_responses.find_by(delphi_participant: @participant).score
    assert_nil second_statement.delphi_responses.find_by(delphi_participant: @participant)
  end

  test "submitting for good with every statement scored succeeds" do
    patch delphi_participant_portal_url(@participant.token), params: {
      mode: "final",
      responses: { @statement.id.to_s => { score: "5" } }
    }

    assert_redirected_to delphi_participant_portal_url(@participant.token)
    assert_equal "Respostas registradas. Obrigado por participar!", flash[:notice]
  end

  test "once a round is finalized, the participant sees a closed notice instead of the form or their own answers" do
    patch delphi_participant_portal_url(@participant.token), params: {
      mode: "final",
      responses: { @statement.id.to_s => { score: "5", comment: "Fechado" } }
    }

    get delphi_participant_portal_url(@participant.token)

    assert_response :success
    assert_select "form[data-controller=?]", "delphi-response-autosave", count: 0
    assert_match I18n.t("journey.research.delphi.portal.completed.nothing_else"), @response.body
    assert_no_match I18n.t("journey.research.delphi.portal.no_open_round"), @response.body
    assert_no_match "Proposição pública", @response.body
    assert_no_match "Fechado", @response.body
  end

  test "submitting for good with a statement left unscored is rejected, but what was filled is still saved as a draft" do
    second_statement = @round.delphi_statements.create!(body: "Segunda proposição")

    patch delphi_participant_portal_url(@participant.token), params: {
      mode: "final",
      responses: { @statement.id.to_s => { score: "5" }, second_statement.id.to_s => { score: "" } }
    }

    assert_redirected_to delphi_participant_portal_url(@participant.token)
    assert_match(/sem nota/, flash[:alert])
    assert_equal 5, @statement.delphi_responses.find_by(delphi_participant: @participant).score
  end

  test "a background autosave request saves silently and replies with a confirmation message, no flash" do
    patch delphi_participant_portal_url(@participant.token), params: {
      responses: { @statement.id.to_s => { score: "2" } }
    }, as: :json

    assert_response :success
    json = JSON.parse(@response.body)
    assert_match(/Salvo automaticamente/, json["message"])
    assert_equal 2, @statement.delphi_responses.find_by(delphi_participant: @participant).score
    assert_nil flash[:notice]
  end

  test "a signed-in user cannot open a participant link invited to a different email" do
    sign_in users(:two)

    get delphi_participant_portal_url(@participant.token)

    assert_response :forbidden
    assert_select "h1", I18n.t("journey.research.delphi.portal.wrong_account_title")
    assert_no_match(/Proposição pública/, @response.body)
  end

  test "a signed-in participant can open their own link when the account email matches" do
    @participant.update!(email: users(:two).email)
    sign_in users(:two)

    get delphi_participant_portal_url(@participant.token)

    assert_response :success
    assert_match "Proposição pública", @response.body
  end

  test "a signed-in researcher can still open the pretest link for their own study" do
    pretest_participant = @study.delphi_participants.create!(name: "Pré-teste", email: "pre-teste@example.com", test: true)
    sign_in users(:one)

    get delphi_participant_portal_url(pretest_participant.token)

    assert_response :success
  end

  test "an unknown token renders not found instead of raising" do
    get delphi_participant_portal_url("token-invalido")

    assert_response :not_found
  end

  test "a removed participant's link no longer works" do
    @participant.update!(status: :removed)

    get delphi_participant_portal_url(@participant.token)

    assert_response :not_found
    assert_select "h1", "Convite não encontrado"
  end

  test "a participant's link stops working once the study is completed" do
    @study.update!(status: :completed)

    get delphi_participant_portal_url(@participant.token)

    assert_response :not_found
    assert_select "h1", "Estudo encerrado"
  end

  test "a participant's link stops working once the last allowed round is closed" do
    @study.update!(max_rounds: 1)
    @round.close!

    get delphi_participant_portal_url(@participant.token)
    assert_response :not_found
    assert_select "h1", "Estudo encerrado"

    patch delphi_participant_portal_url(@participant.token), params: { responses: { @statement.id.to_s => { score: "3" } } }
    assert_response :not_found
    assert_not DelphiResponse.exists?(delphi_participant: @participant)
  end

  test "a participant's link stops working once the study is archived" do
    @study.update!(status: :archived)

    get delphi_participant_portal_url(@participant.token)

    assert_response :not_found
    assert_select "h1", "Estudo encerrado"
  end

  test "responses are rejected once the round is closed" do
    @round.close!

    assert_no_difference "DelphiResponse.count" do
      patch delphi_participant_portal_url(@participant.token), params: {
        responses: { @statement.id.to_s => { score: "3" } }
      }
    end
    assert_redirected_to delphi_participant_portal_url(@participant.token)
  end

  test "opening the portal counts as an access to the current round, and the count survives a round change" do
    get delphi_participant_portal_url(@participant.token)
    get delphi_participant_portal_url(@participant.token)
    get delphi_participant_portal_url(@participant.token)

    assert_equal 3, @participant.reload.round_access_count_for(@round)

    @round.close!
    other_round = @study.delphi_rounds.create!
    other_round.delphi_statements.create!(body: "Outra proposição")
    other_round.open!

    get delphi_participant_portal_url(@participant.token)

    assert_equal 1, @participant.reload.round_access_count_for(other_round)
    assert_equal 0, @participant.round_access_count_for(@round)
  end

  test "a round already finalized by the participant rejects further submissions, even while still open" do
    @statement.delphi_responses.create!(delphi_participant: @participant, score: 4)
    @participant.update!(last_finalized_round_id: @round.id)

    assert_no_difference -> { @statement.delphi_responses.find_by(delphi_participant: @participant).score } do
      patch delphi_participant_portal_url(@participant.token), params: {
        responses: { @statement.id.to_s => { score: "1", comment: "tentando mudar depois de encerrado" } }
      }
    end

    assert_redirected_to delphi_participant_portal_url(@participant.token)
    follow_redirect!
    assert_match I18n.t("journey.research.delphi.portal.round_already_finalized"), @response.body

    patch delphi_participant_portal_url(@participant.token),
      params: { responses: { @statement.id.to_s => { score: "1" } } },
      as: :json
    assert_response :unprocessable_entity
  end
end
