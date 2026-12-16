class ResearchContributorsController < ApplicationController
  before_action :ensure_personal_area!
  before_action :set_research_contributor, only: %i[accept decline destroy]

  def mine
    @pending_contributions = current_user.research_contributions.pending.includes(:contributable).order(created_at: :desc)
    @active_contributions = current_user.research_contributions.accepted.includes(:contributable).order(created_at: :desc)
  end

  def accept
    authorize! :accept, @research_contributor
    @research_contributor.accept!
    redirect_to mine_research_contributors_path, notice: t("research_collaboration.responses.accepted")
  end

  def decline
    authorize! :decline, @research_contributor
    @research_contributor.decline!
    redirect_to mine_research_contributors_path, notice: t("research_collaboration.responses.declined")
  end

  def destroy
    authorize! :destroy, @research_contributor
    @research_contributor.destroy!
    redirect_to mine_research_contributors_path, notice: t("research_collaboration.responses.left")
  end

  private

  def set_research_contributor
    @research_contributor = ResearchContributor.find_by(id: params[:id], user_id: current_user.id)
    return if @research_contributor

    redirect_to mine_research_contributors_path, alert: t("research_collaboration.responses.not_found")
  end
end
