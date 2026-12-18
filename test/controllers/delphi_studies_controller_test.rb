require "test_helper"

class DelphiStudiesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @user = users(:admin)
    @research_project = @user.research_projects.create!(title: "Projeto Delphi")
    sign_in @user
  end

  test "the mine page lists studies the user is running and studies they still need to respond to" do
    @research_project.delphi_studies.create!(title: "Estudo que conduzo", scale_min: 1, scale_max: 5, status: :in_progress)
    @research_project.delphi_studies.create!(title: "Estudo em preparação", scale_min: 1, scale_max: 5, status: :draft)

    other_project = users(:one).research_projects.create!(title: "Projeto de outra pessoa")
    other_study = other_project.delphi_studies.create!(title: "Estudo de outra pessoa", scale_min: 1, scale_max: 5)
    round = other_study.delphi_rounds.create!
    round.delphi_statements.create!(body: "Proposição")
    round.open!
    participant = other_study.delphi_participants.create!(name: @user.name, email: @user.email, user: @user)

    get mine_delphi_studies_url

    assert_response :success
    assert_match "Estudo que conduzo", @response.body
    assert_no_match "Estudo em preparação", @response.body
    assert_match "Estudo de outra pessoa", @response.body
    assert_select "a[href=?]", delphi_participant_portal_path(participant.token)
  end

  test "a participant who already finalized the current round no longer shows up as pending on the mine page" do
    other_project = users(:one).research_projects.create!(title: "Projeto de outra pessoa")
    other_study = other_project.delphi_studies.create!(title: "Estudo já respondido", scale_min: 1, scale_max: 5)
    round = other_study.delphi_rounds.create!
    round.delphi_statements.create!(body: "Proposição")
    round.open!
    other_study.delphi_participants.create!(name: @user.name, email: @user.email, user: @user, last_finalized_round_id: round.id)

    get mine_delphi_studies_url

    assert_response :success
    assert_no_match "Estudo já respondido", @response.body
  end

  test "new study form comes pre-filled with the default consent terms, which can be customized" do
    get new_research_project_delphi_study_url(@research_project)
    assert_response :success
    assert_select "textarea#delphi_study_consent_terms", text: DelphiStudy::DEFAULT_CONSENT_TERMS

    custom_terms = "<p>Termo de consentimento personalizado para esta técnica.</p>"
    assert_difference "DelphiStudy.count", 1 do
      post research_project_delphi_studies_url(@research_project), params: {
        delphi_study: { title: "Estudo com termo próprio", variant: "classic", consent_terms: custom_terms }
      }
    end
    study = @research_project.delphi_studies.last
    assert_equal custom_terms, study.consent_terms
  end

  test "scale legends can be set when creating a study and shown back when editing it" do
    post research_project_delphi_studies_url(@research_project), params: {
      delphi_study: {
        title: "Estudo com legendas", variant: "classic", scale_min: 1, scale_max: 5,
        scale_legends: { "1" => "Discordo totalmente", "5" => "Concordo totalmente" }
      }
    }
    study = @research_project.delphi_studies.last
    assert_equal({ "1" => "Discordo totalmente", "5" => "Concordo totalmente" }, study.scale_legends)

    get edit_research_project_delphi_study_url(@research_project, study)
    assert_response :success
    assert_select "input#delphi_study_scale_legends_1[value=?]", "Discordo totalmente"
    assert_select "input#delphi_study_scale_legends_5[value=?]", "Concordo totalmente"
  end

  test "a non-admin cannot create a new Delphi study" do
    non_admin = users(:one)
    project = non_admin.research_projects.create!(title: "Projeto de usuário comum")
    sign_in non_admin

    get new_research_project_delphi_study_url(project)
    assert_response :redirect

    assert_no_difference "DelphiStudy.count" do
      post research_project_delphi_studies_url(project), params: {
        delphi_study: { title: "Tentativa sem permissão", variant: "classic" }
      }
    end
    assert_response :redirect
  end

  test "owner creates a study, invites a participant and runs a full round" do
    get new_research_project_delphi_study_url(@research_project)
    assert_response :success

    assert_difference "DelphiStudy.count", 1 do
      post research_project_delphi_studies_url(@research_project), params: {
        delphi_study: { title: "Consenso sobre X", variant: "classic", consensus_threshold: 60 }
      }
    end
    study = @research_project.delphi_studies.last
    assert_redirected_to research_project_delphi_study_url(@research_project, study)

    assert_difference "DelphiParticipant.count", 1 do
      assert_emails 1 do
        post research_project_delphi_study_delphi_participants_url(@research_project, study), params: {
          delphi_participant: { name: "Especialista Convidado", email: "especialista@example.com" }
        }
      end
    end
    participant = study.delphi_participants.last
    assert participant.invited?
    assert_not participant.registered?

    assert_difference "DelphiRound.count", 1 do
      post research_project_delphi_study_delphi_rounds_url(@research_project, study), params: { delphi_round: { instructions: "Avalie de 1 a 5" } }
    end
    round = study.delphi_rounds.last
    assert round.draft?

    assert_difference "DelphiStatement.count", 1 do
      post research_project_delphi_study_delphi_round_delphi_statements_url(@research_project, study, round), params: { delphi_statement: { body: "Proposição inicial" } }
    end
    statement = round.delphi_statements.last

    assert_emails 1 do
      patch open_research_project_delphi_study_delphi_round_url(@research_project, study, round)
    end
    assert round.reload.open?

    DelphiResponse.create!(delphi_statement: statement, delphi_participant: participant, score: 5)

    patch close_research_project_delphi_study_delphi_round_url(@research_project, study, round)
    assert round.reload.closed?
    assert round.consensus_reached?

    get research_project_delphi_study_delphi_round_url(@research_project, study, round)
    assert_response :success
    assert_select "li", text: /Especialista Convidado/

    patch complete_research_project_delphi_study_url(@research_project, study)
    assert study.reload.completed?

    get research_project_delphi_study_url(@research_project, study)
    assert_response :success

    get edit_research_project_delphi_study_url(@research_project, study)
    assert_response :success
  end

  test "the study page shows live partial results for an open round, before it closes" do
    study = @research_project.delphi_studies.create!(title: "Resultados ao vivo", scale_min: 1, scale_max: 5)
    round = study.delphi_rounds.create!
    statement = round.delphi_statements.create!(body: "Proposição em avaliação")
    participant = study.delphi_participants.create!(name: "Ana", email: "ana-live@example.com", terms_accepted_at: Time.current, qualifications: "x")
    round.open!
    DelphiResponse.create!(delphi_statement: statement, delphi_participant: participant, score: 4, comment: "Concordo")

    get research_project_delphi_study_url(@research_project, study)

    assert_response :success
    assert_match I18n.t("journey.research.delphi.live_results.title", number: round.number), @response.body
    assert_match "Ana", @response.body
    assert_no_match I18n.t("journey.research.delphi.consolidation.title"), @response.body
  end

  test "the live partial results section disappears once the round is closed, replaced by the consolidated results" do
    study = @research_project.delphi_studies.create!(title: "Resultados consolidados depois", scale_min: 1, scale_max: 5)
    round = study.delphi_rounds.create!
    statement = round.delphi_statements.create!(body: "Proposição final")
    participant = study.delphi_participants.create!(name: "Bia", email: "bia-live@example.com", terms_accepted_at: Time.current, qualifications: "x")
    round.open!
    DelphiResponse.create!(delphi_statement: statement, delphi_participant: participant, score: 5)
    round.close!

    get research_project_delphi_study_url(@research_project, study)

    assert_response :success
    assert_no_match I18n.t("journey.research.delphi.live_results.title", number: round.number), @response.body
    assert_match I18n.t("journey.research.delphi.consolidation.title"), @response.body
  end

  test "filtering live results by group only counts that group's responses" do
    study = @research_project.delphi_studies.create!(title: "Resultados por grupo", scale_min: 1, scale_max: 5)
    round = study.delphi_rounds.create!
    statement = round.delphi_statements.create!(body: "Proposição avaliada por grupos")
    group_enfermeiros = study.delphi_participant_groups.create!(name: "Enfermeiros")
    nurse = study.delphi_participants.create!(name: "Carla", email: "carla-live@example.com", terms_accepted_at: Time.current, qualifications: "x", delphi_participant_group: group_enfermeiros)
    doctor = study.delphi_participants.create!(name: "Diego", email: "diego-live@example.com", terms_accepted_at: Time.current, qualifications: "x")
    round.open!
    DelphiResponse.create!(delphi_statement: statement, delphi_participant: nurse, score: 5)
    DelphiResponse.create!(delphi_statement: statement, delphi_participant: doctor, score: 1)

    get research_project_delphi_study_url(@research_project, study, delphi_group_id: group_enfermeiros.id)

    assert_response :success
    assert_match I18n.t("journey.research.delphi.statements.responses_received", count: 1), @response.body
    assert_no_match I18n.t("journey.research.delphi.statements.responses_received", count: 2), @response.body
    assert_match "100.0%", @response.body
  end

  test "creating, renaming and removing a participant group" do
    study = @research_project.delphi_studies.create!(title: "Estudo com grupos")

    assert_difference "DelphiParticipantGroup.count", 1 do
      post research_project_delphi_study_delphi_participant_groups_url(@research_project, study), params: { delphi_participant_group: { name: "Enfermeiros" } }
    end
    group = study.delphi_participant_groups.last
    assert_redirected_to research_project_delphi_study_path(@research_project, study, anchor: "participantes")

    patch research_project_delphi_study_delphi_participant_group_url(@research_project, study, group), params: { delphi_participant_group: { name: "Equipe de enfermagem" } }
    assert_equal "Equipe de enfermagem", group.reload.name

    assert_difference "DelphiParticipantGroup.count", -1 do
      delete research_project_delphi_study_delphi_participant_group_url(@research_project, study, group)
    end
  end

  test "assigning a participant to a group" do
    study = @research_project.delphi_studies.create!(title: "Estudo com participante")
    group = study.delphi_participant_groups.create!(name: "Enfermeiros")
    participant = study.delphi_participants.create!(name: "Carla", email: "carla-assign@example.com")

    patch research_project_delphi_study_delphi_participant_url(@research_project, study, participant), params: { delphi_participant: { delphi_participant_group_id: group.id } }

    assert_equal group, participant.reload.delphi_participant_group
  end

  test "inviting a registered user without typing name or email copies them from the user's account" do
    study = @research_project.delphi_studies.create!(title: "Estudo com convidado cadastrado")
    registered_user = users(:one)

    assert_difference "DelphiParticipant.count", 1 do
      post research_project_delphi_study_delphi_participants_url(@research_project, study), params: {
        delphi_participant: { user_id: registered_user.id, name: "", email: "" }
      }
    end

    participant = study.delphi_participants.last
    assert_equal registered_user, participant.user
    assert_equal registered_user.name, participant.name
    assert_equal registered_user.email, participant.email
  end

  test "an accepted collaborator can view and manage a study, but a merely invited one cannot" do
    other_owner = users(:two)
    shared_project = other_owner.research_projects.create!(title: "Projeto compartilhado")
    shared_study = shared_project.delphi_studies.create!(title: "Estudo compartilhado")
    contributor = shared_project.research_contributors.create!(user: @user)
    contributor.accept!

    get research_project_delphi_study_url(shared_project, shared_study)
    assert_response :success

    patch toggle_public_results_research_project_delphi_study_url(shared_project, shared_study)
    assert shared_study.reload.results_public?

    pending_owner = users(:one)
    other_project = pending_owner.research_projects.create!(title: "Projeto sem vínculo aceito")
    other_study = other_project.delphi_studies.create!(title: "Estudo sem vínculo aceito")
    other_project.research_contributors.create!(user: @user)

    get research_project_delphi_study_url(other_project, other_study)
    assert_response :not_found
  end

  test "a non-owner cannot reach another user's study" do
    other_owner = users(:two)
    other_project = other_owner.research_projects.create!(title: "Projeto de outro usuário")
    other_study = other_project.delphi_studies.create!(title: "Estudo de outro usuário")

    get research_project_delphi_study_url(other_project, other_study)

    assert_response :not_found
  end

  test "new round carries over statements that did not reach consensus" do
    study = @research_project.delphi_studies.create!(title: "Estudo", consensus_threshold: 100)
    participant_a = study.delphi_participants.create!(name: "Especialista A", email: "especialista2@example.com")
    participant_b = study.delphi_participants.create!(name: "Especialista B", email: "especialista3@example.com")
    first_round = study.delphi_rounds.create!
    statement = first_round.delphi_statements.create!(body: "Sem consenso ainda")
    first_round.open!
    DelphiResponse.create!(delphi_statement: statement, delphi_participant: participant_a, score: 1)
    DelphiResponse.create!(delphi_statement: statement, delphi_participant: participant_b, score: 5)
    first_round.close!
    assert_not statement.reload.consensus_reached?

    post research_project_delphi_study_delphi_rounds_url(@research_project, study), params: { delphi_round: {} }

    second_round = study.delphi_rounds.order(:number).last
    assert_equal 2, second_round.number
    assert_equal 1, second_round.delphi_statements.count
    assert_equal statement.body, second_round.delphi_statements.first.body
    assert_equal statement, second_round.delphi_statements.first.previous_statement
  end

  test "the new round button is available even while another round is still in draft or open" do
    study = @research_project.delphi_studies.create!(title: "Estudo com rodada aberta")
    draft_round = study.delphi_rounds.create!

    get research_project_delphi_study_url(@research_project, study)
    assert_select "#new-round-modal", count: 1

    draft_round.open!

    get research_project_delphi_study_url(@research_project, study)
    assert_select "#new-round-modal", count: 1

    post research_project_delphi_study_delphi_rounds_url(@research_project, study), params: { delphi_round: {} }
    assert_equal 2, study.delphi_rounds.count
  end

  test "statement body and response comments entered as rich text are not double-escaped" do
    study = @research_project.delphi_studies.create!(title: "Estudo com rich text", results_public: true)
    participant = study.delphi_participants.create!(name: "Especialista Rich Text", email: "richtext@example.com")
    round = study.delphi_rounds.create!
    statement = round.delphi_statements.create!(body: "<p>Proposição com <strong>formatação</strong></p>")
    round.open!
    DelphiResponse.create!(delphi_statement: statement, delphi_participant: participant, score: 4, comment: "<p>Comentário com <em>ênfase</em></p>")
    round.close!

    get research_project_delphi_study_delphi_round_url(@research_project, study, round)
    assert_response :success
    assert_select "p strong", text: "formatação"
    assert_select "div.text-muted em", text: "ênfase"
    assert_no_match(/&lt;p&gt;/, @response.body)

    study.update!(results_public: true)
    get delphi_public_results_url(study.public_token)
    assert_response :success
    assert_select "p strong", text: "formatação"
    assert_no_match(/&lt;p&gt;/, @response.body)
  end

  test "exports a PDF report with rounds, statements and responses" do
    study = @research_project.delphi_studies.create!(title: "Estudo para relatório", objective: "<p>Objetivo</p>", consensus_threshold: 70)
    participant = study.delphi_participants.create!(name: "Especialista PDF", email: "pdf@example.com")
    round = study.delphi_rounds.create!
    statement = round.delphi_statements.create!(body: "Proposição do relatório")
    round.open!
    DelphiResponse.create!(delphi_statement: statement, delphi_participant: participant, score: 5, comment: "Comentário de teste")
    round.close!

    get report_pdf_research_project_delphi_study_url(@research_project, study)

    assert_response :success
    assert_equal "application/pdf", @response.media_type
    assert @response.body.start_with?("%PDF")
  end

  test "the PDF report renders with groups, estimated dates and a pretest participant without failing" do
    study = @research_project.delphi_studies.create!(title: "Estudo para relatório", objective: "<p>Objetivo</p>", consensus_threshold: 70,
                                                       estimated_start_date: Date.new(2026, 1, 10), estimated_end_date: Date.new(2026, 6, 30))
    group = study.delphi_participant_groups.create!(name: "Enfermeiros")
    participant = study.delphi_participants.create!(name: "Especialista PDF", email: "pdf@example.com", delphi_participant_group: group)
    pretest = study.delphi_participants.create!(name: "Pretest", email: "pretest@example.com", test: true)
    round = study.delphi_rounds.create!(estimated_start_date: Date.new(2026, 1, 10), estimated_end_date: Date.new(2026, 2, 10))
    statement = round.delphi_statements.create!(body: "Proposição do relatório")
    round.open!
    DelphiResponse.create!(delphi_statement: statement, delphi_participant: participant, score: 5, comment: "Comentário de teste")
    DelphiResponse.create!(delphi_statement: statement, delphi_participant: pretest, score: 1, comment: "Não deve aparecer no relatório")
    round.close!

    get report_pdf_research_project_delphi_study_url(@research_project, study)

    assert_response :success
    assert_equal "application/pdf", @response.media_type
  end

  test "exports an anonymized PDF report that still renders successfully" do
    study = @research_project.delphi_studies.create!(title: "Estudo para relatório anonimizado", consensus_threshold: 70)
    participant = study.delphi_participants.create!(name: "Especialista Anônimo", email: "anonimo@example.com", qualifications: "Mestre em Educação")
    round = study.delphi_rounds.create!
    statement = round.delphi_statements.create!(body: "Proposição do relatório")
    round.open!
    DelphiResponse.create!(delphi_statement: statement, delphi_participant: participant, score: 5, comment: "Comentário de teste")
    round.close!

    get report_pdf_research_project_delphi_study_url(@research_project, study, anonymize: 1)

    assert_response :success
    assert_equal "application/pdf", @response.media_type
    assert_match(/anonimizado/, @response.headers["Content-Disposition"])
  end

  test "hides declined and removed participants from the study page unless asked to show them" do
    study = @research_project.delphi_studies.create!(title: "Estudo com participantes removidos", scale_min: 1, scale_max: 5)
    active = study.delphi_participants.create!(name: "Ana Ativa", email: "ativo@example.com", status: :active)
    declined = study.delphi_participants.create!(name: "Beatriz Recusante", email: "recusou@example.com", status: :declined)
    removed = study.delphi_participants.create!(name: "Carlos Excluido", email: "removido@example.com", status: :removed)

    get research_project_delphi_study_url(@research_project, study)
    assert_match active.name, @response.body
    assert_no_match declined.name, @response.body
    assert_no_match removed.name, @response.body

    get research_project_delphi_study_url(@research_project, study, show_all_participants: "1")
    assert_match active.name, @response.body
    assert_match declined.name, @response.body
    assert_match removed.name, @response.body
  end

  test "shows a participant as having completed the current round instead of just participating" do
    study = @research_project.delphi_studies.create!(title: "Estudo com rodada concluída", scale_min: 1, scale_max: 5)
    round = study.delphi_rounds.create!
    round.delphi_statements.create!(body: "Proposição")
    round.open!
    finished = study.delphi_participants.create!(name: "Finalizou", email: "finalizou@example.com", status: :active, last_finalized_round_id: round.id)
    in_progress = study.delphi_participants.create!(name: "Em andamento", email: "andamento@example.com", status: :active)

    get research_project_delphi_study_url(@research_project, study)

    assert_match I18n.t("journey.research.delphi.participants.statuses.completed_round"), @response.body
    assert_select "tr", text: /#{Regexp.escape(in_progress.name)}/ do
      assert_select ".badge", text: I18n.t("journey.research.delphi.participants.statuses.active")
    end

    resend_path = resend_invite_research_project_delphi_study_delphi_participant_path(@research_project, study, finished)
    assert_select "form[action=?]", resend_path, count: 0

    resend_path = resend_invite_research_project_delphi_study_delphi_participant_path(@research_project, study, in_progress)
    assert_select "form[action=?]", resend_path, count: 1
  end

  test "lets the researcher open a participant's filled-out questionnaire" do
    study = @research_project.delphi_studies.create!(title: "Estudo com respostas", scale_min: 1, scale_max: 5)
    round = study.delphi_rounds.create!
    statement = round.delphi_statements.create!(body: "Proposição avaliada")
    round.open!
    participant = study.delphi_participants.create!(name: "Respondente", email: "respondente@example.com")
    DelphiResponse.create!(delphi_statement: statement, delphi_participant: participant, score: 4, comment: "Meu comentário")

    get research_project_delphi_study_url(@research_project, study)
    assert_select "a[href=?]", research_project_delphi_study_delphi_participant_path(@research_project, study, participant)

    get research_project_delphi_study_delphi_participant_url(@research_project, study, participant)

    assert_response :success
    assert_match "Proposição avaliada", @response.body
    assert_match "Meu comentário", @response.body
  end

  test "does not offer to view answers for a participant who has not responded yet" do
    study = @research_project.delphi_studies.create!(title: "Estudo sem respostas", scale_min: 1, scale_max: 5)
    round = study.delphi_rounds.create!
    round.delphi_statements.create!(body: "Proposição avaliada")
    round.open!
    participant = study.delphi_participants.create!(name: "Sem resposta", email: "semresposta@example.com")

    get research_project_delphi_study_url(@research_project, study)

    assert_select "a[href=?]", research_project_delphi_study_delphi_participant_path(@research_project, study, participant), count: 0
  end

  test "each participant has a button to copy their personal link, except removed ones" do
    study = @research_project.delphi_studies.create!(title: "Links pessoais", scale_min: 1, scale_max: 5)
    ana = study.delphi_participants.create!(name: "Ana", email: "ana-link@example.com")
    bia = study.delphi_participants.create!(name: "Bia", email: "bia-link@example.com")
    bia.removed!

    get research_project_delphi_study_url(@research_project, study, show_all_participants: "1")

    assert_response :success
    assert_select "button[data-controller='copy-link'][data-copy-link-url-value='#{delphi_participant_portal_url(ana.token)}']", 1
    assert_select "button[data-copy-link-url-value='#{delphi_participant_portal_url(bia.token)}']", 0
  end
end
