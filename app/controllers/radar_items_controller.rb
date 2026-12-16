class RadarItemsController < ApplicationController
  include AttachmentMerging

  PUBLIC_LIMIT = 12
  # Whose research the radar may be narrowed to.
  RESEARCH_SCOPES = { "mine" => :owned_by, "participating" => :contributed_by, "both" => :owned_or_contributed_by }.freeze

  before_action :ensure_personal_area!
  before_action :set_company
  before_action :set_visible_radar_item, only: :show
  before_action :set_owned_radar_item, only: %i[edit update destroy]
  before_action :set_origin_research_project, only: %i[new create]
  before_action :load_institution_items, only: %i[new create]
  before_action :set_parent_allowed, only: %i[new create edit update]

  def index
    @radar = RadarLayout.new(filtered_radar_items.for_listing)
    return if @company

    @filtered_research = research_projects.find_by(id: params[:research_project_id])
    @public_items = RadarItem.shared_suggestions_for(current_user, query: params[:public_q])
  end

  def show
    @linked_research_projects = @radar_item.research_projects.merge(ResearchProject.owned_or_contributed_by(current_user)).prioritized
    visible = @company ? radar_items : RadarItem.visible_to(current_user)
    @calls = visible.where(parent_id: @radar_item.id).for_listing.sort_by { |call| [ call.next_milestone&.days || Float::INFINITY, call.name ] }
    @parent_visible = @radar_item.parent_id && visible.exists?(id: @radar_item.parent_id)
    @subscribed = current_user.radar_subscriptions.exists?(radar_item: @radar_item)
  end

  def new
    @radar_item = build_radar_item(parent: main_items.find_by(id: params[:parent_id]))
    if (parent = @radar_item.parent)
      @radar_item.assign_attributes(kind: parent.kind, shared_publicly: parent.shared_publicly)
    end
    @selected_research_projects = [ @origin_research_project ].compact
  end

  def create
    @radar_item = build_radar_item(radar_item_params)
    if save_radar_item
      redirect_to (@origin_research_project ? research_project_path(@origin_research_project, anchor: "radar") : helpers.radar_entry_path(@radar_item.parent || @radar_item)), notice: t("radar.flashes.created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @selected_research_projects = @radar_item.research_projects.merge(research_projects).to_a
  end

  def update
    @radar_item.assign_attributes(radar_item_params)
    if save_radar_item
      redirect_to entry_path, notice: t("radar.flashes.updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @radar_item.destroy!
    redirect_to index_path, notice: t("radar.flashes.destroyed")
  end

  private

  # Overridden by the radar of an institution.
  def set_company; end

  def radar_items
    current_user.radar_items
  end

  def build_radar_item(attributes = {})
    current_user.radar_items.new(attributes)
  end

  def main_items
    radar_items.main.order(:name)
  end

  # An item that already holds calls cannot become a call itself.
  def set_parent_allowed
    @parent_allowed = !@radar_item&.calls&.exists? && main_items.where.not(id: @radar_item&.id).exists?
  end

  def research_projects
    ResearchProject.owned_or_contributed_by(current_user)
  end

  def index_path
    radar_items_path
  end

  def entry_path
    helpers.radar_entry_path(@radar_item)
  end

  def save_radar_item
    @selected_research_projects = @company ? [] : research_projects.where(id: params[:radar_item][:research_project_ids]).to_a
    return false unless @radar_item.valid?

    RadarItem.transaction do
      @radar_item.save!
      sync_research_projects
    end
    @radar_item.image.purge_later if params[:radar_item][:remove_image] == "1" && params[:radar_item][:image].blank?
    true
  end

  # Links to research the user can no longer reach are left as they are.
  def sync_research_projects
    return if @company

    selected_ids = @selected_research_projects.map(&:id)
    @radar_item.radar_item_links.where(research_project_id: research_projects.select(:id)).where.not(research_project_id: selected_ids).destroy_all
    (selected_ids - @radar_item.radar_item_links.pluck(:research_project_id)).each do |id|
      @radar_item.radar_item_links.create!(research_project_id: id)
    end
  end

  def set_visible_radar_item
    @radar_item = RadarItem.visible_to(current_user).find(params[:id])
  end

  def set_owned_radar_item
    @radar_item = radar_items.find(params[:id])
  end

  def set_origin_research_project
    @origin_research_project = research_projects.find_by(id: params[:from_research_project_id]) unless @company
  end

  # Coming from a research project, its own page already offers these.
  def load_institution_items
    @institution_items = @origin_research_project || params[:parent_id].present? ? [] : RadarItem.suggestions_for(current_user)
  end

  def filtered_radar_items
    items = @company ? radar_items : personal_radar_items
    items = items.where(kind: params[:kind]) if RadarItem.kinds.key?(params[:kind])
    if params[:research_project_id] == "none"
      items = items.without_research
    elsif params[:research_project_id].present?
      items = items.where(id: RadarItemLink.where(research_project_id: params[:research_project_id]).select(:radar_item_id))
    end
    items
  end

  # Through a research one takes part in, the items other people linked to it show up too.
  def personal_radar_items
    scope = RESEARCH_SCOPES[params[:research_scope]]
    return RadarItem.on_radar_of(current_user) unless scope

    links = RadarItemLink.where(research_project_id: ResearchProject.public_send(scope, current_user).select(:id))
    RadarItem.visible_to(current_user).where(id: links.select(:radar_item_id))
  end

  def radar_item_params
    permitted = params.require(:radar_item).permit(:parent_id, :shared_publicly, :kind, :name, :acronym, :year, :impact, :image, *RadarItem::URL_FIELDS, *RadarItem::DATE_FIELDS, :notes)
    permitted.delete(:image) if permitted[:image].blank?
    # Anything else would show the name of an item the user may not see.
    permitted[:parent_id] = main_items.find_by(id: permitted[:parent_id])&.id if permitted.key?(:parent_id)
    permitted.merge(templates: merged_attachments(@radar_item || RadarItem.new, :templates, params[:radar_item]))
  end
end
