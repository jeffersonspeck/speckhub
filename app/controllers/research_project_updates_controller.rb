class ResearchProjectUpdatesController < ApplicationController
  include Reorderable

  before_action :ensure_personal_area!
  before_action :set_research_project
  before_action :set_research_project_update, only: %i[update destroy toggle_status move_up move_down]

  def create
    @research_project_update = @research_project.research_project_updates.new(update_params.merge(user: current_user))
    if @research_project_update.save
      redirect_to research_project_path(@research_project, anchor: "update-#{@research_project_update.id}"), notice: t("journey.research.timeline.update_created")
    else
      redirect_to research_project_path(@research_project, anchor: "new-update"), alert: @research_project_update.errors.full_messages.to_sentence
    end
  end

  def update
    raise CanCan::AccessDenied unless manageable?(@research_project_update)

    if @research_project_update.update(update_params)
      redirect_to research_project_path(@research_project, anchor: "update-#{@research_project_update.id}"), notice: t("journey.research.timeline.update_updated")
    else
      redirect_to research_project_path(@research_project, anchor: "update-#{@research_project_update.id}"), alert: @research_project_update.errors.full_messages.to_sentence
    end
  end

  def destroy
    raise CanCan::AccessDenied unless manageable?(@research_project_update)

    @research_project_update.destroy!
    redirect_to research_project_path(@research_project, anchor: "new-update"), notice: t("journey.research.timeline.update_removed")
  end

  def toggle_status
    @research_project_update.update!(status: @research_project_update.pending? ? :addressed : :pending)
    redirect_to research_project_path(@research_project, anchor: "update-#{@research_project_update.id}")
  end

  def move_up
    reorder_by(scope: @research_project.research_project_updates.prioritized, record: @research_project_update, field: :priority, offset: -1, descending: true)
    redirect_to research_project_path(@research_project, anchor: "update-#{@research_project_update.id}"), notice: t("app.common.order_updated")
  end

  def move_down
    reorder_by(scope: @research_project.research_project_updates.prioritized, record: @research_project_update, field: :priority, offset: 1, descending: true)
    redirect_to research_project_path(@research_project, anchor: "update-#{@research_project_update.id}"), notice: t("app.common.order_updated")
  end

  private

  def set_research_project
    @research_project = ResearchProject.owned_or_contributed_by(current_user).find(params[:research_project_id])
  end

  def set_research_project_update
    @research_project_update = @research_project.research_project_updates.find(params[:id])
  end

  def manageable?(record)
    @research_project.user_id == current_user.id || record.user_id == current_user.id
  end

  def update_params
    params.require(:research_project_update).permit(:body, attachments: [])
  end
end
