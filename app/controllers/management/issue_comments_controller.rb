module Management
  class IssueCommentsController < BaseController
    def create
      @issue = @company.issues.find(params[:issue_id])
      authorize! :create, IssueComment.new(issue: @issue, user: current_user)
      @comment = @issue.issue_comments.build(comment_params.merge(user: current_user))

      if @comment.save
        redirect_to management_issue_path(@issue), notice: t("management.comments.flashes.created")
      else
        @comments = @issue.issue_comments.includes(:user, attachments_attachments: :blob).chronological
        render "management/issues/show", status: :unprocessable_entity
      end
    end

    private

    def comment_params
      params.require(:issue_comment).permit(:body, attachments: [])
    end
  end
end
