class DelphiParticipantGroupsController < ApplicationController
  before_action :ensure_personal_area!
  before_action :set_accessible_delphi_study
  before_action :set_delphi_participant_group, only: %i[update destroy]

  def create
    @delphi_participant_group = @delphi_study.delphi_participant_groups.new(delphi_participant_group_params)
    if @delphi_participant_group.save
      redirect_to research_project_delphi_study_path(@research_project, @delphi_study, anchor: "participantes"), notice: t("journey.research.delphi.flashes.group_created")
    else
      redirect_to research_project_delphi_study_path(@research_project, @delphi_study, anchor: "participantes"), alert: @delphi_participant_group.errors.full_messages.to_sentence
    end
  end

  def update
    if @delphi_participant_group.update(delphi_participant_group_params)
      redirect_to research_project_delphi_study_path(@research_project, @delphi_study, anchor: "participantes"), notice: t("journey.research.delphi.flashes.group_updated")
    else
      redirect_to research_project_delphi_study_path(@research_project, @delphi_study, anchor: "participantes"), alert: @delphi_participant_group.errors.full_messages.to_sentence
    end
  end

  def destroy
    @delphi_participant_group.destroy!
    redirect_to research_project_delphi_study_path(@research_project, @delphi_study, anchor: "participantes"), notice: t("journey.research.delphi.flashes.group_removed")
  end

  private

  def set_accessible_delphi_study
    @research_project = ResearchProject.owned_or_contributed_by(current_user).find(params[:research_project_id])
    @delphi_study = @research_project.delphi_studies.find(params[:delphi_study_id])
  end

  def set_delphi_participant_group
    @delphi_participant_group = @delphi_study.delphi_participant_groups.find(params[:id])
  end

  def delphi_participant_group_params
    params.require(:delphi_participant_group).permit(:name)
  end
end
