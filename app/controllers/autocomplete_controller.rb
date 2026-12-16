class AutocompleteController < ApplicationController
  LIMIT = 20
  RESOURCES = %w[users companies journey_categories research_portfolios research_projects certificate_templates contributor_roles radar_events].freeze

  before_action :validate_resource!

  def show
    results = send("#{params[:resource]}_results")
    render json: { results: fixed_results + results.limit(LIMIT).map { |record| serialize(record) } }
  end

  private

  def validate_resource!
    raise ActiveRecord::RecordNotFound unless params[:resource].in?(RESOURCES)
  end

  def users_results
    return search(User.where(active: true), %w[name email document]) if params[:context] == "contributors"

    company = selected_company
    raise CanCan::AccessDenied unless company && can_manage_company?(company)

    excluded_ids = company.company_users.select(:user_id)
    search(User.where.not(id: excluded_ids).where.not(id: company.created_by), %w[name email document])
  end

  # The radar's filter can also ask for what has no research at all.
  def fixed_results
    return [] unless params[:resource] == "research_projects" && params[:context] == "radar_filter"

    label = t("radar.filters.without_research")
    label.downcase.include?(params[:q].to_s.strip.downcase) ? [ { id: "none", text: label, secondary: nil } ] : []
  end

  # Events and journals that may hold calls, on one's own radar or the institution's.
  def radar_events_results
    scope = current_user.radar_items
    if params[:company_id].present?
      company = selected_company
      raise ActiveRecord::RecordNotFound unless company && company.id == params[:company_id].to_i

      authorize! :list, RadarItem.new(company: company)
      scope = company.radar_items
    end
    search(scope.main.where.not(id: params[:except].presence), %w[name acronym])
  end

  def research_projects_results
    return search(ResearchProject.owned_or_contributed_by(current_user).where.not(status: :published), %w[title]) if params[:context].in?(%w[radar radar_filter])

    scope = current_user.research_projects
    scope = scope.where.not(id: ResearchProject.where(research_portfolio_id: params[:research_portfolio_id]).select(:id)) if params[:research_portfolio_id].present?
    search(scope, %w[title])
  end

  def companies_results
    scope = case params[:context]
    when "relationship"
      company = selected_company
      raise CanCan::AccessDenied unless company && can_manage_company?(company)
      Company.active.where.not(id: company.id)
    when "research"
      Company.active
    else
      selectable_companies
    end
    search(scope, %w[name city document])
  end

  def journey_categories_results
    search(current_user.journey_categories, %w[name])
  end

  def research_portfolios_results
    search(current_user.research_portfolios, %w[name])
  end

  def contributor_roles_results
    search(ContributorRole.active, %w[name])
  end

  def certificate_templates_results
    company = accessible_companies.find(params[:company_id])

    search(company.certificate_templates, %w[name])
  end

  def search(scope, columns)
    query = params[:q].to_s.strip
    return scope.order(columns.first) if query.blank?

    pattern = "%#{ActiveRecord::Base.sanitize_sql_like(query)}%"
    condition = columns.map { |column| "#{scope.klass.table_name}.#{column} ILIKE :query" }.join(" OR ")
    scope.where(condition, query: pattern).order(columns.first)
  end

  def serialize(record)
    secondary = case record
    when User then record.anonymized_email
    when Company then record.city
    when ResearchProject then t("journey.research.statuses.#{record.status}") if params[:context].in?(%w[radar radar_filter])
    when RadarItem then [ record.acronym, record.year ].compact_blank.join(" · ").presence
    end
    text = record.respond_to?(:name) ? record.name : record.title
    { id: record.id, text: text, secondary: secondary }
  end

  def can_manage_company?(company)
    current_user.admin? || current_user.master? || company.created_by == current_user.id
  end
end
