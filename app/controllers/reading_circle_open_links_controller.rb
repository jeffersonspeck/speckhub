# The circle's shared link: anyone who has it can join without signing in. Joining creates a
# participant with its own personal hashed link, through which they can come back and edit.
class ReadingCircleOpenLinksController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[show create]
  before_action :set_reading_circle

  def show
    if user_signed_in? && (existing = @reading_circle.reading_circle_participants.where.not(status: :removed).find_by(user_id: current_user.id))
      return redirect_to reading_circle_portal_path(existing.token)
    end

    @participant = @reading_circle.reading_circle_participants.new(name: current_user&.name, email: current_user&.email)
    @analysis = @participant.analysis
  end

  def create
    @participant = @reading_circle.reading_circle_participants.new(
      participant_params.merge(source: :open_link, status: :active, submitted_at: Time.current, user: current_user)
    )
    @analysis = @participant.build_reading_circle_analysis(analysis_params)

    saved = ReadingCircleParticipant.transaction do
      (@participant.save && @analysis.save) || raise(ActiveRecord::Rollback)
    end

    if saved
      redirect_to reading_circle_portal_path(@participant.token), notice: t("reading_circles.portal.joined")
    else
      @participant.errors.merge!(@analysis.errors)
      render :show, status: :unprocessable_entity
    end
  end

  private

  def set_reading_circle
    @reading_circle = ReadingCircle.find_by(public_token: params[:token])
    return render "reading_circle_responses/not_found", status: :not_found if @reading_circle.blank? || !@reading_circle.open_link_enabled?

    render "reading_circle_responses/closed", status: :gone if @reading_circle.closed?
  end

  def participant_params
    params.fetch(:reading_circle_participant, {}).permit(:name, :email)
  end

  def analysis_params
    params.fetch(:reading_circle_analysis, {}).permit(:body, attachments: [])
  end
end
