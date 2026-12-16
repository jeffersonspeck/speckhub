class DiscoverController < ApplicationController
  def index
    profiles = JourneyProfile.where(public: true).includes(:user)
    public_events = Event.where(public: true, published: true).includes(:company)

    companies = Company.active

    if params[:q].present?
      query = "%#{ActiveRecord::Base.sanitize_sql_like(params[:q])}%"
      profiles = profiles.joins(:user).where("users.name ILIKE ? OR journey_profiles.headline ILIKE ?", query, query)
      companies = companies.where("name ILIKE ?", query)
      public_events = public_events.where(
        "events.name ILIKE :query OR events.description ILIKE :query OR events.speaker ILIKE :query OR events.city ILIKE :query",
        query: query
      )
    end

    @profiles = profiles.where.not(user_id: current_user.id).order(updated_at: :desc).limit(30)
    @companies = companies.order(:name).limit(30)
    @public_events = public_events.order(start_date: :desc).limit(30)

    memberships = current_user.company_users.includes(:company, :company_role).order(created_at: :desc)
    @invitations = memberships.pending.where(initiated_by: :institution)
    @accepted_memberships = memberships.accepted
    @owned_companies = current_user.created_companies.active
      .where.not(id: @accepted_memberships.select(:company_id))
      .order(:name)
    @memberships_by_company_id = memberships
      .where(company_id: @companies.map(&:id))
      .index_by(&:company_id)
    @owned_company_ids = current_user.created_companies.where(id: @companies.map(&:id)).pluck(:id)
    @follows_by_key = current_user.follows.index_by { |follow| [follow.followable_type, follow.followable_id] }
  end
end
