class DelphiResponsesController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[show update accept decline]
  before_action :set_delphi_participant

  def show
    @delphi_study = @delphi_participant.delphi_study
    @current_round = current_round_for(@delphi_participant)
    @finalized_round = @delphi_participant.last_finalized_round
    @completed_round = @current_round if @delphi_participant.finalized_round?(@current_round)
    @current_round = nil if @completed_round
    @delphi_participant.track_round_access!(@current_round) if @current_round
    @delphi_statements = @current_round ? @current_round.delphi_statements.ordered : DelphiStatement.none
    @responses_by_statement = @delphi_participant.delphi_responses.index_by(&:delphi_statement_id)
    @last_closed_round = @delphi_study.delphi_rounds.closed.order(:number).last
  end

  def update
    @delphi_study = @delphi_participant.delphi_study

    unless @delphi_participant.test? || @delphi_participant.terms_accepted?
      return portal_error(t("journey.research.delphi.portal.terms_required"))
    end

    @current_round = current_round_for(@delphi_participant)

    return portal_error(t("journey.research.delphi.portal.round_unavailable")) if @current_round.blank?
    return portal_error(t("journey.research.delphi.portal.round_already_finalized")) if @delphi_participant.finalized_round?(@current_round)

    save_responses(@current_round)
    @delphi_participant.update!(status: :active, last_responded_at: Time.current)

    if params[:mode] == "final"
      if missing_scores?(@current_round)
        return portal_error(t("journey.research.delphi.portal.missing_scores_alert"))
      end

      @delphi_participant.update!(last_finalized_round_id: @current_round.id)
    end

    if request.format.json?
      render json: { message: t("journey.research.delphi.portal.autosave_saved_at", time: Time.current.strftime("%H:%M")) }
    else
      notice = params[:mode] == "final" ? t("journey.research.delphi.portal.responses_saved") : t("journey.research.delphi.portal.draft_saved")
      redirect_to delphi_participant_portal_path(@delphi_participant.token), notice: notice
    end
  end

  def accept
    if @delphi_participant.update(qualifications: accept_params[:qualifications], terms_accepted_at: Time.current)
      redirect_to delphi_participant_portal_path(@delphi_participant.token), notice: t("journey.research.delphi.portal.terms_accepted")
    else
      redirect_to delphi_participant_portal_path(@delphi_participant.token), alert: @delphi_participant.errors.full_messages.to_sentence
    end
  end

  def decline
    @delphi_participant.update!(status: :declined)
    redirect_to delphi_participant_portal_path(@delphi_participant.token), notice: t("journey.research.delphi.portal.declined")
  end

  private

  def accept_params
    params.fetch(:delphi_participant, {}).permit(:qualifications)
  end

  # O participante de pré-teste (validação do instrumento) pode visualizar e responder a
  # uma rodada ainda em preparação, para que o pesquisador veja o formulário como ele vai
  # aparecer e teste os valores antes de convidar especialistas de verdade. Um participante
  # real só pode responder a uma rodada já aberta.
  def current_round_for(participant)
    open_round = @delphi_study.delphi_rounds.open.first
    return open_round if open_round
    return @delphi_study.delphi_rounds.draft.order(:number).last if participant.test?

    nil
  end

  def set_delphi_participant
    @delphi_participant = DelphiParticipant.find_by!(token: params[:token])
    return render "delphi_responses/pretest_expired", status: :not_found if @delphi_participant.pretest_expired?
    return render "delphi_responses/not_found", status: :not_found if @delphi_participant.removed?
    return render "delphi_responses/study_closed", status: :not_found if @delphi_participant.delphi_study.closed_for_participants?
    return render "delphi_responses/wrong_account", status: :forbidden if signed_in_as_different_email?
  rescue ActiveRecord::RecordNotFound
    render "delphi_responses/not_found", status: :not_found
  end

  # Um link de participante é pessoal: se alguém já está autenticado com uma conta cujo
  # e-mail não é o convidado deste link específico, não deixamos nem visualizar, para não
  # misturar identidades (ex.: alguém encaminhou o link e quem abriu está logado com a própria conta).
  # O link de pré-teste é exceção: ele existe justamente para o pesquisador abrir logado, com
  # um e-mail interno fictício que nunca vai bater com a conta de quem está testando.
  def signed_in_as_different_email?
    return false if @delphi_participant.test?

    user_signed_in? && !current_user.email.casecmp?(@delphi_participant.email)
  end

  def portal_error(message)
    if request.format.json?
      render json: { error: message }, status: :unprocessable_entity
    else
      redirect_to delphi_participant_portal_path(@delphi_participant.token), alert: message
    end
  end

  def missing_scores?(round)
    answered_statement_ids = @delphi_participant.delphi_responses.where.not(score: nil).select(:delphi_statement_id)
    round.delphi_statements.where.not(id: answered_statement_ids).exists?
  end

  def save_responses(round)
    responses_params.each do |statement_id, attributes|
      statement = round.delphi_statements.find_by(id: statement_id)
      next unless statement

      response = DelphiResponse.find_or_initialize_by(delphi_statement: statement, delphi_participant: @delphi_participant)
      response.score = attributes[:score].presence
      response.comment = attributes[:comment]
      response.save!
    end
  end

  def responses_params
    params.fetch(:responses, {}).to_unsafe_h
  end
end
