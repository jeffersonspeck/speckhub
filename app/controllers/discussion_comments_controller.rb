class DiscussionCommentsController < ApplicationController
  before_action :set_discussion, only: :create
  before_action :set_comment, only: :destroy

  def create
    raise CanCan::AccessDenied if current_user.master? || !@discussion.open?

    @comment = @discussion.discussion_comments.new(comment_params.merge(user: current_user))
    if @comment.save
      redirect_to discussion_path(@discussion, anchor: "comment-#{@comment.id}"), notice: t("community.comments.created")
    else
      comments = @discussion.discussion_comments.includes(:user, attachments_attachments: :blob).chronological
      @comments_by_parent = comments.group_by(&:parent_id)
      render "discussions/show", status: :unprocessable_entity
    end
  end

  def destroy
    allowed = current_user.admin? || current_user.master? || @comment.user_id == current_user.id
    raise CanCan::AccessDenied unless allowed

    discussion = @comment.discussion
    @comment.destroy!
    redirect_to discussion_path(discussion), notice: t("community.comments.destroyed")
  end

  private

  def set_discussion
    @discussion = Discussion.visible_to_community.find(params[:discussion_id])
  end

  def set_comment
    @comment = DiscussionComment.find(params[:id])
  end

  def comment_params
    params.require(:discussion_comment).permit(:body, :anonymous, :parent_id, attachments: [])
  end
end
