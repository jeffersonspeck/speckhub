class DiscussionsController < ApplicationController
  include AttachmentMerging

  before_action :set_discussion, only: %i[show edit update destroy]
  before_action :ensure_community_author!, only: %i[new create]
  before_action :ensure_editor!, only: %i[edit update destroy]

  def index
    @discussions = Discussion.includes(user: :journey_profile)
    @discussions = @discussions.visible_to_community unless current_user.admin? || current_user.master?

    if params[:q].present?
      query = "%#{ActiveRecord::Base.sanitize_sql_like(params[:q])}%"
      @discussions = @discussions.where("title ILIKE :query OR body ILIKE :query", query: query)
    end

    @discussions = @discussions.where(user: current_user) if params[:scope] == "mine"
    @discussions = @discussions.where(status: params[:status]) if Discussion.statuses.key?(params[:status])

    date_from = parsed_date(params[:date_from])
    date_to = parsed_date(params[:date_to])
    @discussions = @discussions.where(created_at: date_from.beginning_of_day..) if date_from
    @discussions = @discussions.where(created_at: ..date_to.end_of_day) if date_to

    @discussions = apply_discussion_order(@discussions)
    @discussions = @discussions.page(params[:page]).per(20)
  end

  def show
    @comment = @discussion.discussion_comments.new
    comments = @discussion.discussion_comments.includes({ user: :journey_profile }, attachments_attachments: :blob).chronological
    comments = comments.visible unless current_user.admin? || current_user.master?
    @comments_by_parent = comments.group_by(&:parent_id)
  end

  def new
    @discussion = current_user.discussions.new
  end

  def create
    @discussion = current_user.discussions.new(discussion_params)
    if @discussion.save
      redirect_to @discussion, notice: t("community.discussions.created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    attachments = merged_attachments(@discussion, :attachments, params[:discussion])
    if @discussion.update(discussion_params.merge(attachments: attachments))
      redirect_to @discussion, notice: t("community.discussions.updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @discussion.destroy!
    redirect_to discussions_path, notice: t("community.discussions.destroyed")
  end

  private

  def set_discussion
    scope = current_user.admin? || current_user.master? ? Discussion.all : Discussion.visible_to_community
    @discussion = scope.find(params[:id])
  end

  def ensure_community_author!
    raise CanCan::AccessDenied if current_user.master?
  end

  def ensure_editor!
    allowed = current_user.admin? || current_user.master? || @discussion.user_id == current_user.id
    raise CanCan::AccessDenied unless allowed
  end

  def discussion_params
    permitted = params.require(:discussion).permit(:title, :body, :anonymous, :status, attachments: [])
    permitted.delete(:status) unless current_user.admin? || current_user.master?
    permitted
  end

  def parsed_date(value)
    return if value.blank?

    Date.iso8601(value)
  rescue Date::Error
    nil
  end

  def apply_discussion_order(scope)
    case params[:sort]
    when "newest"
      scope.order(created_at: :desc)
    when "oldest"
      scope.order(created_at: :asc)
    when "most_commented"
      scope.order(comments_count: :desc, updated_at: :desc)
    else
      scope.order(updated_at: :desc)
    end
  end
end
