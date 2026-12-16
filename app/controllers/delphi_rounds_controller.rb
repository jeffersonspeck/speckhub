class DelphiRoundsController < ApplicationController
  before_action :ensure_personal_area!
  before_action :set_accessible_delphi_study
  before_action :set_delphi_round, only: %i[show update open close start_pretest reset_pretest]

  def show
    @delphi_statements = @delphi_round.delphi_statements.includes(:delphi_responses, delphi_statement_edits: :user).ordered
    @new_delphi_statement = @delphi_round.delphi_statements.new
    @pretest_participant = @delphi_study.delphi_participants.test_participants.first
    @delphi_participant_groups = @delphi_study.delphi_participant_groups.ordered
    @selected_group = @delphi_participant_groups.find_by(id: params[:delphi_group_id])
    @group_participant_ids = @selected_group&.delphi_participants&.real&.pluck(:id)
  end

  def create
    @delphi_round = @delphi_study.delphi_rounds.new(delphi_round_params)
    if @delphi_round.save
      carry_over_unresolved_statements(@delphi_round)
      redirect_to research_project_delphi_study_delphi_round_path(@research_project, @delphi_study, @delphi_round), notice: t("journey.research.delphi.flashes.round_created")
    else
      redirect_to research_project_delphi_study_path(@research_project, @delphi_study, anchor: "rodadas"), alert: @delphi_round.errors.full_messages.to_sentence
    end
  end

  def update
    if @delphi_round.update(delphi_round_params)
      redirect_to research_project_delphi_study_delphi_round_path(@research_project, @delphi_study, @delphi_round), notice: t("journey.research.delphi.flashes.round_updated")
    else
      redirect_to research_project_delphi_study_delphi_round_path(@research_project, @delphi_study, @delphi_round), alert: @delphi_round.errors.full_messages.to_sentence
    end
  end

  def open
    @delphi_round.open!
    notify_participants(@delphi_round)
    redirect_to research_project_delphi_study_delphi_round_path(@research_project, @delphi_study, @delphi_round), notice: t("journey.research.delphi.flashes.round_opened")
  end

  def close
    @delphi_round.close!
    redirect_to research_project_delphi_study_delphi_round_path(@research_project, @delphi_study, @delphi_round), notice: t("journey.research.delphi.flashes.round_closed")
  end

  def start_pretest
    participant = @delphi_study.delphi_participants.test_participants.first_or_create! do |p|
      p.name = t("journey.research.delphi.pretest.participant_name")
      p.email = "pre-teste-estudo-#{@delphi_study.id}@validacao.speckhub.interno"
      p.test = true
    end
    participant.refresh_pretest_access!
    redirect_to delphi_participant_portal_path(participant.token)
  end

  def reset_pretest
    participant = @delphi_study.delphi_participants.test_participants.first
    if participant
      participant.delphi_responses.where(delphi_statement_id: @delphi_round.delphi_statements.select(:id)).destroy_all
      participant.update!(status: :invited, terms_accepted_at: nil, qualifications: nil)
    end
    redirect_to research_project_delphi_study_delphi_round_path(@research_project, @delphi_study, @delphi_round), notice: t("journey.research.delphi.pretest.reset_done")
  end

  private

  def set_accessible_delphi_study
    @research_project = ResearchProject.owned_or_contributed_by(current_user).find(params[:research_project_id])
    @delphi_study = @research_project.delphi_studies.find(params[:delphi_study_id])
  end

  def set_delphi_round
    @delphi_round = @delphi_study.delphi_rounds.find(params[:id])
  end

  def delphi_round_params
    params.fetch(:delphi_round, {}).permit(:title, :instructions, :judgment_question, :estimated_start_date, :estimated_end_date)
  end

  def carry_over_unresolved_statements(round)
    previous_round = @delphi_study.delphi_rounds.closed.where.not(id: round.id).order(:number).last
    return if previous_round.blank?

    previous_round.delphi_statements.where(consensus_reached: false).ordered.each_with_index do |statement, index|
      round.delphi_statements.create!(body: statement.body, position: index + 1, origin: :seed, previous_statement: statement)
    end
  end

  def notify_participants(round)
    @delphi_study.active_participants.find_each do |participant|
      DelphiParticipantMailer.round_opened(participant, round).deliver_now
    rescue StandardError => e
      Rails.logger.error("DelphiParticipant##{participant.id} round_opened notification failed: #{e.message}")
    end
  end
end
