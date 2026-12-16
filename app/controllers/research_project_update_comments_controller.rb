class ResearchProjectUpdateCommentsController < ApplicationController
  before_action :ensure_personal_area!
  before_action :set_research_project
  before_action :set_research_project_update
  before_action :set_comment, only: %i[update destroy toggle_status]

  def create
    if @research_project.published?
      return redirect_to research_project_path(@research_project, anchor: "update-#{@research_project_update.id}"), alert: t("journey.research.timeline.published_locked")
    end

    @comment = @research_project_update.comments.new(comment_params.merge(user: current_user))
    if @comment.save
      redirect_to research_project_path(@research_project, anchor: "comment-#{@comment.id}"), notice: t("journey.research.timeline.comment_created")
    else
      redirect_to research_project_path(@research_project, anchor: "update-#{@research_project_update.id}"), alert: @comment.errors.full_messages.to_sentence
    end
  end

  def update
    raise CanCan::AccessDenied unless manageable?(@comment)

    if @research_project.published?
      return redirect_to research_project_path(@research_project, anchor: "comment-#{@comment.id}"), alert: t("journey.research.timeline.published_locked")
    end

    if @comment.update(comment_params)
      redirect_to research_project_path(@research_project, anchor: "comment-#{@comment.id}"), notice: t("journey.research.timeline.comment_updated")
    else
      redirect_to research_project_path(@research_project, anchor: "comment-#{@comment.id}"), alert: @comment.errors.full_messages.to_sentence
    end
  end

  def destroy
    raise CanCan::AccessDenied unless manageable?(@comment)

    @comment.destroy!
    redirect_to research_project_path(@research_project, anchor: "update-#{@research_project_update.id}"), notice: t("journey.research.timeline.comment_removed")
  end

  def toggle_status
    @comment.update!(status: @comment.pending? ? :addressed : :pending)
    redirect_to research_project_path(@research_project, anchor: "comment-#{@comment.id}")
  end

  private

  def set_research_project
    @research_project = ResearchProject.owned_or_contributed_by(current_user).find(params[:research_project_id])
  end

  def set_research_project_update
    @research_project_update = @research_project.research_project_updates.find(params[:update_id])
  end

  def set_comment
    @comment = @research_project_update.comments.find(params[:id])
  end

  def manageable?(record)
    @research_project.user_id == current_user.id || record.user_id == current_user.id
  end

  def comment_params
    params.require(:research_project_update_comment).permit(:body, attachments: [])
  end
end
