# A participant's personal page in a reading circle, reached by the hashed link (no sign-in needed):
# reads the shared text and sends or edits their analysis (text and attachments) while the circle is open.
class ReadingCircleResponsesController < ApplicationController
  include AttachmentMerging

  skip_before_action :authenticate_user!, only: %i[show update]
  before_action :set_participant
  before_action :ensure_circle_open!, only: :update

  def show
    @analysis = @participant.analysis
  end

  def update
    @analysis = @participant.analysis
    form_params = params.fetch(:reading_circle_analysis, {})
    @analysis.assign_attributes(body: form_params[:body], attachments: merged_attachments(@analysis, :attachments, form_params))

    if @analysis.save
      @participant.update!(status: :active, submitted_at: Time.current)
      redirect_to reading_circle_portal_path(@participant.token), notice: t("reading_circles.portal.saved")
    else
      render :show, status: :unprocessable_entity
    end
  end

  private

  def set_participant
    @participant = ReadingCircleParticipant.includes(:reading_circle).find_by(token: params[:token])
    return render "reading_circle_responses/not_found", status: :not_found if @participant.blank? || @participant.removed?

    @reading_circle = @participant.reading_circle
    render "reading_circle_responses/wrong_account", status: :forbidden if signed_in_as_different_email?
  end

  # An invitation link is personal: if someone signed in with another account opens it (e.g. a forwarded
  # e-mail), we do not show it, to avoid mixing identities. Same rule as the Delphi participant portal.
  def signed_in_as_different_email?
    return false unless @participant.invited? && @participant.email.present?

    user_signed_in? && !current_user.email.casecmp?(@participant.email)
  end

  def ensure_circle_open!
    return if @reading_circle.accepting_analyses?

    redirect_to reading_circle_portal_path(@participant.token), alert: t("reading_circles.portal.closed_alert")
  end
end
