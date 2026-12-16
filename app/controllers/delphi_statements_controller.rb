class DelphiStatementsController < ApplicationController
  before_action :ensure_personal_area!
  before_action :set_accessible_delphi_round
  before_action :set_delphi_statement, only: %i[update destroy]

  def create
    @delphi_statement = @delphi_round.delphi_statements.new(delphi_statement_params)
    @delphi_statement.position = (@delphi_round.delphi_statements.maximum(:position) || 0) + 1
    unless @delphi_statement.save
      flash[:alert] = @delphi_statement.errors.full_messages.to_sentence
    end
    redirect_to research_project_delphi_study_delphi_round_path(@research_project, @delphi_study, @delphi_round)
  end

  def update
    unless @delphi_statement.editable?
      redirect_to research_project_delphi_study_delphi_round_path(@research_project, @delphi_study, @delphi_round), alert: t("journey.research.delphi.statements.not_editable")
      return
    end

    previous_body = @delphi_statement.body
    previous_internal_notes = @delphi_statement.internal_notes

    if @delphi_statement.update(delphi_statement_update_params)
      if previous_body != @delphi_statement.body || previous_internal_notes != @delphi_statement.internal_notes
        @delphi_statement.delphi_statement_edits.create!(
          user: current_user,
          previous_body: previous_body,
          new_body: @delphi_statement.body,
          previous_internal_notes: previous_internal_notes,
          new_internal_notes: @delphi_statement.internal_notes
        )
      end
      redirect_to research_project_delphi_study_delphi_round_path(@research_project, @delphi_study, @delphi_round), notice: t("journey.research.delphi.statements.updated")
    else
      redirect_to research_project_delphi_study_delphi_round_path(@research_project, @delphi_study, @delphi_round), alert: @delphi_statement.errors.full_messages.to_sentence
    end
  end

  def destroy
    @delphi_statement.destroy!
    redirect_to research_project_delphi_study_delphi_round_path(@research_project, @delphi_study, @delphi_round), notice: t("journey.research.delphi.flashes.statement_removed")
  end

  private

  def set_accessible_delphi_round
    @research_project = ResearchProject.owned_or_contributed_by(current_user).find(params[:research_project_id])
    @delphi_study = @research_project.delphi_studies.find(params[:delphi_study_id])
    @delphi_round = @delphi_study.delphi_rounds.find(params[:delphi_round_id])
  end

  def set_delphi_statement
    @delphi_statement = @delphi_round.delphi_statements.find(params[:id])
  end

  def delphi_statement_params
    params.require(:delphi_statement).permit(:title, :body, :internal_notes, :origin, :previous_statement_id)
  end

  def delphi_statement_update_params
    params.require(:delphi_statement).permit(:title, :body, :internal_notes)
  end
end
