class ReadingCircleParticipantsController < ApplicationController
  before_action :ensure_personal_area!
  before_action :set_accessible_reading_circle
  before_action :set_participant, only: %i[destroy resend_invite]

  def create
    participant = @reading_circle.reading_circle_participants.new(participant_params.merge(source: :invited))
    if participant.save
      redirect_to circle_participants_path, notice: t("reading_circles.flashes.participant_invited")
    else
      redirect_to circle_participants_path, alert: participant.errors.full_messages.to_sentence
    end
  end

  def destroy
    @participant.update!(status: :removed)
    redirect_to circle_participants_path, notice: t("reading_circles.flashes.participant_removed")
  end

  def resend_invite
    return redirect_to(circle_participants_path, alert: t("reading_circles.flashes.participant_reinvite_failed")) if @participant.email.blank?

    ReadingCircleMailer.invitation(@participant).deliver_now
    redirect_to circle_participants_path, notice: t("reading_circles.flashes.participant_reinvited")
  rescue StandardError
    redirect_to circle_participants_path, alert: t("reading_circles.flashes.participant_reinvite_failed")
  end

  private

  def set_accessible_reading_circle
    @research_project = ResearchProject.owned_or_contributed_by(current_user).find(params[:research_project_id])
    @reading_circle = @research_project.reading_circles.find(params[:reading_circle_id])
  end

  def set_participant
    @participant = @reading_circle.reading_circle_participants.find(params[:id])
  end

  def circle_participants_path
    research_project_reading_circle_path(@research_project, @reading_circle, anchor: "participantes")
  end

  def participant_params
    params.require(:reading_circle_participant).permit(:name, :email, :user_id)
  end
end
