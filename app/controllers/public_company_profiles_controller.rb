class PublicCompanyProfilesController < ApplicationController
  RESEARCH_PER_PAGE = 9

  skip_before_action :authenticate_user!, only: :show

  def show
    @company = Company.active.find_by!(slug: params[:slug])
    @company.increment!(:views_count) unless current_user&.access_to_company?(@company)
    @members = load_members

    @public_research_count = public_research.count

    @research_status_filter = params[:status] if ResearchProject.statuses.key?(params[:status])
    research = public_research
    research = research.where(status: @research_status_filter) if @research_status_filter
    if params[:q].present?
      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(params[:q])}%"
      research = research.where("research_projects.title ILIKE ?", pattern)
    end
    @research_projects = research.prioritized.page(params[:page]).per(RESEARCH_PER_PAGE)
  end

  private

  def load_members
    return [] unless @company.show_members?

    @company.company_users.accepted.includes(:company_role, user: :journey_profile)
      .order("users.name")
      .select { |membership| membership.user.public_journey_profile }
  end

  def public_research
    @company.research_projects
      .publicly_listed
      .where(user_id: JourneyProfile.where(public: true).select(:user_id))
      .includes(:journey_category, :user)
  end
end
