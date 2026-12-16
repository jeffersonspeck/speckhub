# The owner of a research or project reminds one collaborator, or all of those who have not
# joined yet, that they were added to it.
class ResearchContributorAlertsController < ApplicationController
  before_action :ensure_personal_area!

  def create
    owner_record = find_owner_record
    contributors = owner_record.research_contributors.ordered
    contributors = contributors.where(id: params[:contributor_id]) if params[:contributor_id].present?
    contributors = contributors.select(&:alertable?)
    sent = contributors.count(&:resend_alert)
    failed = contributors.size - sent

    flash[:notice] = t("research_collaboration.alerts.sent", count: sent) if sent.positive?
    flash[:alert] = t("research_collaboration.alerts.failed", count: failed) if failed.positive?
    flash[:alert] = t("research_collaboration.alerts.none") if contributors.empty?
    redirect_to owner_record
  end

  private

  def find_owner_record
    return current_user.research_projects.find(params[:research_project_id]) if params[:research_project_id]

    current_user.research_portfolios.find(params[:research_portfolio_id])
  end
end
