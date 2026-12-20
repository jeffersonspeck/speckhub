class DelphiRoundsController < ApplicationController
  include ResearchProjectAccess

  before_action :ensure_personal_area!
  before_action :set_readable_delphi_study, only: :show
  before_action :set_accessible_delphi_study, except: :show
  before_action :set_delphi_round, only: %i[show update open close start_pretest reset_pretest remind_pending]

  def show
    # Only the live refresh (which sends live=1) gets the partial stream, and it must not eat a message meant
    # for the next page. Anything else, such as Turbo following a redirect here, gets the whole page.
    if request.format.turbo_stream?
      if params[:live].present?
        flash.keep
      else
        self.formats = [ :html ]
      end
    end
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

  # Reminds everyone who has not finished this round yet, with the deadline when there is one.
  def remind_pending
    back = research_project_delphi_study_delphi_round_path(@research_project, @delphi_study, @delphi_round)
    return redirect_back_or_to(back, alert: t("journey.research.delphi.reminders.round_not_open")) unless @delphi_round.open?

    deadline = @delphi_study.response_deadline_for(@delphi_round)
    sent = 0
    failed = 0
    @delphi_round.pending_participants.find_each do |participant|
      DelphiParticipantMailer.round_reminder(participant, @delphi_round, deadline).deliver_now
      sent += 1
    rescue StandardError => e
      failed += 1
      Rails.logger.error("DelphiParticipant##{participant.id} round_reminder failed: #{e.message}")
    end

    @delphi_round.update!(last_reminder_sent_at: Time.current, last_reminder_count: sent) if sent.positive?
    flash[:alert] = t("journey.research.delphi.reminders.failed", count: failed) if failed.positive?
    flash[:notice] = t("journey.research.delphi.reminders.sent", count: sent) if sent.positive? || failed.zero?
    redirect_back_or_to back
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

  def set_readable_delphi_study
    @research_project = find_readable_research_project(params[:research_project_id])
    @delphi_study = @research_project.delphi_studies.find(params[:delphi_study_id])
  end

  def set_accessible_delphi_study
    @research_project = find_editable_research_project(params[:research_project_id])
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
