class DelphiStudiesController < ApplicationController
  before_action :ensure_personal_area!
  before_action :set_accessible_research_project, except: :mine
  before_action :set_delphi_study, only: %i[show edit update destroy complete toggle_public_results toggle_participant_names report_pdf]
  before_action :ensure_platform_administrator!, only: %i[new create]

  def mine
    accessible_project_ids = ResearchProject.owned_or_contributed_by(current_user).select(:id)
    @open_studies = DelphiStudy.where(research_project_id: accessible_project_ids, status: :in_progress)
                                .includes(:research_project).order(created_at: :desc)

    pending_participations = current_user.delphi_participants.real.where(status: %i[invited active])
                                          .includes(delphi_study: :research_project)
    @pending_participations = pending_participations.select do |participant|
      round = participant.delphi_study.current_round
      round&.open? && !participant.finalized_round?(round)
    end
  end

  def show
    @delphi_rounds = @delphi_study.delphi_rounds.includes(delphi_statements: :delphi_responses).ordered
    @show_all_participants = params[:show_all_participants].present?
    @delphi_participants = @delphi_study.delphi_participants.real.ordered
    @delphi_participants = @delphi_participants.where.not(status: %i[declined removed]) unless @show_all_participants
    @delphi_participant_groups = @delphi_study.delphi_participant_groups.ordered
    @selected_group = @delphi_participant_groups.find_by(id: params[:delphi_group_id])
    @group_participant_ids = @selected_group&.delphi_participants&.real&.pluck(:id)
    @current_round = @delphi_study.current_round
    @new_delphi_round = @delphi_study.delphi_rounds.new
    @new_delphi_participant = @delphi_study.delphi_participants.new
    @new_delphi_participant_group = @delphi_study.delphi_participant_groups.new
  end

  def new
    @delphi_study = @research_project.delphi_studies.new(variant: :classic, consent_terms: DelphiStudy::DEFAULT_CONSENT_TERMS)
  end

  def create
    @delphi_study = @research_project.delphi_studies.new(delphi_study_params)
    @delphi_study.user = current_user
    if @delphi_study.save
      redirect_to research_project_delphi_study_path(@research_project, @delphi_study), notice: t("journey.research.delphi.flashes.created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @delphi_study.update(delphi_study_params)
      redirect_to research_project_delphi_study_path(@research_project, @delphi_study), notice: t("journey.research.delphi.flashes.updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @delphi_study.destroy!
    redirect_to research_project_path(@research_project, anchor: "delphi"), notice: t("journey.research.delphi.flashes.removed")
  end

  def complete
    @delphi_study.update!(status: :completed)
    redirect_to research_project_delphi_study_path(@research_project, @delphi_study), notice: t("journey.research.delphi.flashes.completed")
  end

  def toggle_public_results
    @delphi_study.update!(results_public: !@delphi_study.results_public?)
    notice = @delphi_study.results_public? ? t("journey.research.delphi.flashes.results_made_public") : t("journey.research.delphi.flashes.results_made_private")
    redirect_to research_project_delphi_study_path(@research_project, @delphi_study, anchor: "resultados-publicos"), notice: notice
  end

  def toggle_participant_names
    @delphi_study.update!(show_registered_participant_names: !@delphi_study.show_registered_participant_names?)
    notice = @delphi_study.show_registered_participant_names? ? t("journey.research.delphi.flashes.participant_names_shown") : t("journey.research.delphi.flashes.participant_names_hidden")
    redirect_to research_project_delphi_study_path(@research_project, @delphi_study, anchor: "resultados-publicos"), notice: notice
  end

  def report_pdf
    pdf_data = DelphiStudyPdfExporter.new(@delphi_study).render
    send_data pdf_data, filename: "delphi_#{@delphi_study.id}_relatorio.pdf", type: "application/pdf", disposition: "inline"
  end

  private

  def set_accessible_research_project
    @research_project = ResearchProject.owned_or_contributed_by(current_user).find(params[:research_project_id])
  end

  def set_delphi_study
    @delphi_study = @research_project.delphi_studies.find(params[:id])
  end

  def ensure_platform_administrator!
    raise CanCan::AccessDenied unless current_user.admin? || current_user.master?
  end

  def delphi_study_params
    params.require(:delphi_study).permit(
      :title, :description, :objective, :variant,
      :consensus_threshold, :scale_min, :scale_max, :max_rounds, :stopping_criteria, :consent_terms,
      :estimated_start_date, :estimated_end_date, :hidden_from_researcher,
      scale_legends: {}
    )
  end
end
