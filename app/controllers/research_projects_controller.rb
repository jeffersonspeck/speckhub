class ResearchProjectsController < ApplicationController
  include AttachmentMerging
  include RememberedFilters

  FILTER_KEYS = %i[q status author type research_portfolio_id journey_category_id ownership visibility date_from date_to].freeze

  before_action :set_owned_research_project, only: %i[edit update destroy move_up move_down]
  before_action :set_visible_research_project, only: %i[show]
  before_action :set_participant_research_project, only: %i[notification_preference]
  before_action :ensure_personal_area!
  before_action :load_research_portfolios, only: %i[new create edit update]

  def index
    return if apply_remembered_filters(:research_projects, FILTER_KEYS)

    load_filter_options
    @active_filter_count = FILTER_KEYS.excluding(:q, :status).count { |key| params[key].present? }
    @research_projects = filtered_research_projects
      .includes(:journey_category, :research_portfolio, :user, research_institutions: :company)
      .prioritized
    @research_project_positions = current_user.research_projects.prioritized.pluck(:id).each_with_index.to_h
  end

  def show
    @research_project_participant = owner? || current_contributor&.accepted?
    # Also true for people linked only to the parent project: they read Delphi and reading circles too.
    @research_project_reader = @research_project_participant || ResearchProject.readable_by(current_user).exists?(@research_project.id)
    @research_project_update = @research_project.research_project_updates.new
    @update_status_filter = params[:update_status] if ResearchProjectUpdate.statuses.key?(params[:update_status])
    updates = @research_project.research_project_updates.includes(:user, comments: [:user, attachments_attachments: :blob], attachments_attachments: :blob).prioritized
    updates = updates.where(status: @update_status_filter) if @update_status_filter
    @research_project_updates = updates
    @research_project_update_positions = @research_project.research_project_updates.prioritized.pluck(:id).each_with_index.to_h
    @notify_by_email = owner? ? @research_project.notify_by_email? : current_contributor&.notify_by_email?
    load_radar if @research_project_participant
  end

  def new
    @research_project = current_user.research_projects.new(research_portfolio_id: params[:research_portfolio_id])
  end

  def import
    return if request.get?

    file = params[:file]
    if file.blank?
      flash.now[:alert] = t("journey.research.import.file_required")
      return render :import, status: :unprocessable_entity
    end

    result = ResearchProjects::SpreadsheetImporter.new(
      user: current_user,
      file: file,
      defaults: research_import_defaults
    ).call

    flash[:notice] = t("journey.research.import.completed", created: result.created, skipped: result.skipped)
    flash[:alert] = result.errors.first(10).join(" · ") if result.errors.any?
    redirect_to research_projects_path
  rescue ResearchProjects::SpreadsheetImporter::ImportError => error
    flash.now[:alert] = error.message
    render :import, status: :unprocessable_entity
  end

  def create
    @research_project = current_user.research_projects.new(research_project_params)
    if @research_project.save
      redirect_to @research_project, notice: t("journey.flashes.research_created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    files = merged_attachments(@research_project, :files, params[:research_project])
    if @research_project.update(research_project_params.merge(files: files))
      redirect_to @research_project, notice: t("journey.flashes.research_updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @research_project.destroy!
    redirect_to research_projects_path, notice: t("journey.flashes.research_removed")
  end

  def notification_preference
    notify = ActiveModel::Type::Boolean.new.cast(params[:notify_by_email])
    if owner?
      @research_project.update!(notify_by_email: notify)
    else
      current_contributor&.update!(notify_by_email: notify)
    end

    redirect_to research_project_path(@research_project, anchor: "timeline"), notice: t("journey.research.timeline.notification_preference_updated")
  end

  def move_up
    move_research_project_by(-1)
  end

  def move_down
    move_research_project_by(1)
  end

  private

  def move_research_project_by(offset)
    projects = current_user.research_projects.prioritized.to_a
    current_index = projects.index(@research_project)
    target_index = current_index + offset

    if target_index.between?(0, projects.length - 1)
      projects[current_index], projects[target_index] = projects[target_index], projects[current_index]

      ResearchProject.transaction do
        projects.each_with_index { |project, index| project.update_column(:priority, projects.length - 1 - index) }
      end
    end

    redirect_to research_projects_path, notice: t("journey.flashes.research_order_updated")
  end

  def set_owned_research_project
    @research_project = current_user.research_projects.find(params[:id])
  end

  def set_visible_research_project
    @research_project = ResearchProject.visible_to(current_user).find(params[:id])
  end

  def set_participant_research_project
    @research_project = ResearchProject.owned_or_contributed_by(current_user).find(params[:id])
  end

  def load_radar
    items = @research_project.radar_items.for_listing.to_a
    @radar = RadarLayout.new(items)
    @available_radar_items = RadarItem.on_radar_of(current_user).where.not(id: items).for_listing.sort_by { |item| item.full_name.downcase }
    @institution_radar_items = RadarItem.suggestions_for(current_user, companies: @research_project.companies, except: items)
    @removable_radar_item_ids = owner? ? items.map(&:id) : RadarItem.pickable_by(current_user).where(id: items).ids
  end

  def owner?
    @research_project.user_id == current_user.id
  end

  def current_contributor
    @current_contributor ||= @research_project.research_contributors.find_by(user_id: current_user.id)
  end

  def load_filter_options
    visible = ResearchProject.owned_or_contributed_by(current_user)
    @filter_portfolios = ResearchPortfolio.where(id: visible.select(:research_portfolio_id)).or(ResearchPortfolio.where(user_id: current_user.id)).order(:name).pluck(:name, :id)
    @filter_categories = current_user.journey_categories.order(:position, :name).pluck(:name, :id)
    @filter_types = visible.where.not(research_type: [nil, ""]).distinct.order(:research_type).pluck(:research_type)
  end

  def load_research_portfolios
    @research_portfolios = current_user.research_portfolios.recent_first
  end

  def filtered_research_projects
    projects = ResearchProject.owned_or_contributed_by(current_user)
    projects = projects.where(status: params[:status]) if ResearchProject.statuses.key?(params[:status])
    projects = projects.where(research_portfolio_id: params[:research_portfolio_id]) if params[:research_portfolio_id].present?
    projects = projects.where(journey_category_id: params[:journey_category_id]) if params[:journey_category_id].present?
    projects = projects.where(visibility: params[:visibility]) if ResearchProject.visibilities.key?(params[:visibility])
    case params[:ownership]
    when "mine" then projects = projects.where(user_id: current_user.id)
    when "shared" then projects = projects.where.not(user_id: current_user.id)
    end

    if params[:q].present?
      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(params[:q])}%"
      projects = projects.where("title ILIKE ?", pattern)
    end

    if params[:type].present?
      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(params[:type])}%"
      projects = projects.where("research_type ILIKE ?", pattern)
    end

    if params[:author].present?
      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(params[:author])}%"
      owner_ids = User.where("name ILIKE :p OR email ILIKE :p", p: pattern).select(:id)
      contributor_ids = ResearchContributor.accepted.where(contributable_type: "ResearchProject").where("name ILIKE :p OR email ILIKE :p", p: pattern).select(:contributable_id)
      projects = projects.where(user_id: owner_ids).or(projects.where(id: contributor_ids))
    end

    if (date_from = parse_filter_date(params[:date_from]))
      projects = projects.where("research_projects.created_at >= ?", date_from.beginning_of_day)
    end

    if (date_to = parse_filter_date(params[:date_to]))
      projects = projects.where("research_projects.created_at <= ?", date_to.end_of_day)
    end

    projects
  end

  def parse_filter_date(value)
    Date.parse(value.to_s)
  rescue ArgumentError, TypeError
    nil
  end


  def research_import_defaults
    imported = params.fetch(:research_import, {}).permit(:journey_category_id, :company_id, :visibility).to_h
    company_id = imported.delete(:company_id)
    imported[:research_institutions_attributes] = [{ company_id: company_id }] if company_id.present?
    imported
  end

  def research_project_params
    params.require(:research_project).permit(
      :title, :summary, :journal, :doi, :url, :status, :visibility,
      :started_on, :submitted_on, :approved_on, :camera_ready_on, :presentation_on, :published_on, :journey_category_id,
      :published_social_media, :citation, :submission_owner, :research_type,
      :event_name, :event_url, :event_on, :notes, :research_portfolio_id,
      research_contributors_attributes: %i[id user_id name email company_id contributor_role_id orcid position _destroy],
      research_institutions_attributes: %i[id company_id position _destroy],
      files: []
    )
  end
end
