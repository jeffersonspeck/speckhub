class ResearchPortfoliosController < ApplicationController
  include RememberedFilters

  FILTER_KEYS = %i[q status author research_project_type_id ownership date_from date_to].freeze

  before_action :ensure_personal_area!
  before_action :set_visible_research_portfolio, only: %i[show]
  before_action :set_owned_research_portfolio, only: %i[edit update destroy attach_research detach_research]
  before_action :load_project_types, only: %i[new create edit update]
  before_action :load_research_project_options, only: %i[new create edit update]

  def index
    return if apply_remembered_filters(:research_portfolios, FILTER_KEYS)

    @active_filter_count = FILTER_KEYS.excluding(:q, :status).count { |key| params[key].present? }
    @research_portfolios = filtered_research_portfolios
      .includes(:research_project_type, :research_projects, :user, research_institutions: :company)
      .recent_first
    @research_project_types = ResearchProjectType.active.ordered
  end

  def show
    @research_projects = @research_portfolio.research_projects.includes(:research_contributors, research_institutions: :company).prioritized
  end

  def new
    @research_portfolio = current_user.research_portfolios.new(research_project_type: ResearchProjectType.default_type)
  end

  def create
    @research_portfolio = current_user.research_portfolios.new(research_portfolio_params)
    if @research_portfolio.save
      sync_research_projects
      redirect_to @research_portfolio, notice: t("journey.research_portfolios.created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @research_portfolio.update(research_portfolio_params)
      sync_research_projects
      redirect_to @research_portfolio, notice: t("journey.research_portfolios.updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @research_portfolio.destroy!
    redirect_to research_portfolios_path, notice: t("journey.research_portfolios.destroyed")
  end

  def attach_research
    research = current_user.research_projects.find(params[:research_project_id])
    research.update!(research_portfolio: @research_portfolio)
    redirect_to @research_portfolio, notice: t("journey.research_portfolios.research_attached")
  end

  def detach_research
    research = @research_portfolio.research_projects.find(params[:research_project_id])
    research.update!(research_portfolio: nil)
    redirect_to @research_portfolio, notice: t("journey.research_portfolios.research_detached")
  end

  private

  def set_visible_research_portfolio
    @research_portfolio = ResearchPortfolio.owned_or_contributed_by(current_user).find(params[:id])
  end

  def set_owned_research_portfolio
    @research_portfolio = current_user.research_portfolios.find(params[:id])
  end

  def filtered_research_portfolios
    portfolios = ResearchPortfolio.owned_or_contributed_by(current_user)
    portfolios = portfolios.where(status: params[:status]) if ResearchPortfolio.statuses.key?(params[:status])
    portfolios = portfolios.where(research_project_type_id: params[:research_project_type_id]) if params[:research_project_type_id].present?
    case params[:ownership]
    when "mine" then portfolios = portfolios.where(user_id: current_user.id)
    when "shared" then portfolios = portfolios.where.not(user_id: current_user.id)
    end

    if params[:q].present?
      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(params[:q])}%"
      portfolios = portfolios.where("name ILIKE ?", pattern)
    end

    if params[:author].present?
      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(params[:author])}%"
      owner_ids = User.where("name ILIKE :p OR email ILIKE :p", p: pattern).select(:id)
      contributor_ids = ResearchContributor.accepted.where(contributable_type: "ResearchPortfolio").where("name ILIKE :p OR email ILIKE :p", p: pattern).select(:contributable_id)
      portfolios = portfolios.where(user_id: owner_ids).or(portfolios.where(id: contributor_ids))
    end

    if (date_from = parse_filter_date(params[:date_from]))
      portfolios = portfolios.where("research_portfolios.created_at >= ?", date_from.beginning_of_day)
    end

    if (date_to = parse_filter_date(params[:date_to]))
      portfolios = portfolios.where("research_portfolios.created_at <= ?", date_to.end_of_day)
    end

    portfolios
  end

  def parse_filter_date(value)
    Date.parse(value.to_s)
  rescue ArgumentError, TypeError
    nil
  end

  def research_portfolio_params
    params.require(:research_portfolio).permit(
      :name, :description, :status, :started_on, :ended_on, :research_project_type_id,
      research_contributors_attributes: %i[id user_id name email company_id contributor_role_id orcid position _destroy],
      research_institutions_attributes: %i[id company_id position _destroy]
    )
  end

  def load_project_types
    scope = ResearchProjectType.active
    scope = scope.or(ResearchProjectType.where(id: @research_portfolio.research_project_type_id)) if @research_portfolio&.persisted?
    @research_project_types = scope.ordered
  end

  def load_research_project_options
    @available_research_projects = current_user.research_projects.includes(:research_portfolio).prioritized
    submitted_ids = params.dig(:research_portfolio, :research_project_ids)
    @selected_research_project_ids =
      if submitted_ids.nil?
        @research_portfolio&.research_project_ids || []
      else
        normalize_research_project_ids(submitted_ids)
      end
  end

  def normalize_research_project_ids(ids)
    Array(ids).filter_map { |id| Integer(id, exception: false) }.uniq
  end

  def sync_research_projects
    selected_research = current_user.research_projects.where(id: @selected_research_project_ids)

    ResearchProject.transaction do
      @research_portfolio.research_projects
        .where(user: current_user)
        .where.not(id: selected_research.select(:id))
        .update_all(research_portfolio_id: nil, updated_at: Time.current)

      selected_research.update_all(research_portfolio_id: @research_portfolio.id, updated_at: Time.current)
    end
  end
end
