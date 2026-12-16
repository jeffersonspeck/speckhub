# The radar of one research project: every participant can bring in items from their own
# radar and from the institutions linked to the research.
class ResearchProjectRadarLinksController < ApplicationController
  before_action :ensure_personal_area!
  before_action :set_research_project

  def create
    allowed = RadarItem.where(id: RadarItem.on_radar_of(current_user).select(:id))
      .or(RadarItem.where(id: RadarItem.of_institutions_for(current_user, companies: @research_project.companies).select(:id)))
    items = allowed.where(id: params[:radar_item_ids]).where.not(id: @research_project.radar_item_ids)
    items.each { |item| @research_project.radar_item_links.create!(radar_item: item) }
    flash_type = items.any? ? :notice : :alert
    redirect_to radar_anchor, flash_type => t(items.any? ? "radar.flashes.linked" : "radar.flashes.none_selected")
  end

  # :id is the radar item. The research owner and whoever could add the item may remove it.
  def destroy
    links = @research_project.radar_item_links
    links = links.where(radar_item_id: RadarItem.pickable_by(current_user).select(:id)) unless @research_project.user_id == current_user.id
    links.find_by!(radar_item_id: params[:id]).destroy!
    redirect_to radar_anchor, notice: t("radar.flashes.unlinked")
  end

  private

  def set_research_project
    @research_project = ResearchProject.owned_or_contributed_by(current_user).find(params[:research_project_id])
  end

  def radar_anchor
    research_project_path(@research_project, anchor: "radar")
  end
end
