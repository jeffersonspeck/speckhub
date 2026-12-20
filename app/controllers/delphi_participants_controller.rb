class DelphiParticipantsController < ApplicationController
  include ResearchProjectAccess

  before_action :ensure_personal_area!
  before_action :set_readable_delphi_study, only: :show
  before_action :set_accessible_delphi_study, except: :show
  before_action :set_delphi_participant, only: %i[show update destroy resend_invite]

  def show
    @delphi_rounds = @delphi_study.delphi_rounds.includes(delphi_statements: :delphi_responses).ordered
  end

  def create
    @delphi_participant = @delphi_study.delphi_participants.new(delphi_participant_params)
    if @delphi_participant.save
      redirect_to research_project_delphi_study_path(@research_project, @delphi_study, anchor: "participantes"), notice: t("journey.research.delphi.flashes.participant_invited")
    else
      redirect_to research_project_delphi_study_path(@research_project, @delphi_study, anchor: "participantes"), alert: @delphi_participant.errors.full_messages.to_sentence
    end
  end

  def update
    if @delphi_participant.update(delphi_participant_group_id: params[:delphi_participant][:delphi_participant_group_id].presence)
      redirect_to research_project_delphi_study_path(@research_project, @delphi_study, anchor: "participantes"), notice: t("journey.research.delphi.flashes.participant_updated")
    else
      redirect_to research_project_delphi_study_path(@research_project, @delphi_study, anchor: "participantes"), alert: @delphi_participant.errors.full_messages.to_sentence
    end
  end

  def destroy
    @delphi_participant.update!(status: :removed)
    redirect_to research_project_delphi_study_path(@research_project, @delphi_study, anchor: "participantes"), notice: t("journey.research.delphi.flashes.participant_removed")
  end

  def resend_invite
    DelphiParticipantMailer.invitation(@delphi_participant).deliver_now
    redirect_to research_project_delphi_study_path(@research_project, @delphi_study, anchor: "participantes"), notice: t("journey.research.delphi.flashes.participant_reinvited")
  rescue StandardError
    redirect_to research_project_delphi_study_path(@research_project, @delphi_study, anchor: "participantes"), alert: t("journey.research.delphi.flashes.participant_reinvite_failed")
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

  def set_delphi_participant
    @delphi_participant = @delphi_study.delphi_participants.find(params[:id])
  end

  def delphi_participant_params
    params.require(:delphi_participant).permit(:name, :email, :user_id)
  end
end
