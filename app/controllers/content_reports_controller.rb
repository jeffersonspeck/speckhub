class ContentReportsController < ApplicationController
  before_action :ensure_moderator!, only: %i[index show update]
  before_action :set_report, only: %i[show update]
  before_action :set_reportable, only: %i[new create]

  def index
    @content_reports = ContentReport.includes(:reporter, :reviewed_by, :reportable).recent
    @content_reports = @content_reports.where(status: params[:status]) if ContentReport.statuses.key?(params[:status])
    @content_reports = @content_reports.page(params[:page]).per(25)
  end

  def show; end

  def new
    @content_report = current_user.content_reports.new(reportable: @reportable, reported_url: safe_reported_url)
  end

  def create
    @content_report = current_user.content_reports.new(content_report_params)
    @content_report.reportable = @reportable
    @content_report.reported_url = safe_reported_url
    if @content_report.save
      redirect_to @content_report.reported_url.presence || painel_path, notice: t("moderation.reports.created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    @content_report.mark_reviewed_by!(current_user, moderation_params)
    redirect_to @content_report, notice: t("moderation.reports.updated")
  end

  private

  def ensure_moderator!
    raise CanCan::AccessDenied unless current_user.admin? || current_user.master?
  end

  def set_report
    @content_report = ContentReport.find(params[:id])
  end

  def set_reportable
    type = params[:reportable_type].to_s
    raise ActiveRecord::RecordNotFound unless type.in?(ContentReport::ALLOWED_REPORTABLE_TYPES)

    @reportable = type.constantize.find(params[:reportable_id])
    raise CanCan::AccessDenied unless reportable_visible_to_current_user?
  end

  def safe_reported_url
    candidate = params[:reported_url].presence || request.referer
    return if candidate.blank?

    return candidate if candidate.start_with?("/") && !candidate.start_with?("//")

    uri = URI.parse(candidate)
    return candidate if uri.scheme.in?(%w[http https]) && uri.host == request.host

    nil
  rescue URI::InvalidURIError
    nil
  end

  def reportable_visible_to_current_user?
    return true if current_user.admin? || current_user.master?

    case @reportable
    when Discussion
      !@reportable.hidden?
    when DiscussionComment
      !@reportable.hidden? && !@reportable.discussion.hidden?
    when ResearchProject, CurriculumItem
      @reportable.user_id == current_user.id || @reportable.visibility_public_record?
    when JourneyProfile
      @reportable.user_id == current_user.id || @reportable.public?
    when Event
      (@reportable.public? && @reportable.published?) || current_user.access_to_company?(@reportable.company)
    when Company then @reportable.active?
    when User then @reportable == current_user || @reportable.public_journey_profile.present?
    else false

    end
  end
  def content_report_params
    params.require(:content_report).permit(:reason, :details)
  end

  def moderation_params
    params.require(:content_report).permit(:status, :resolution_notes)
  end
end
