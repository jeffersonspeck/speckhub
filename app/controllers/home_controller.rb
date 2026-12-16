class HomeController < ApplicationController
  def index
    @companies = accessible_companies.order(:name)
    @selected_company = selected_company
    @radar_pins = RadarPin.visible_for(current_user)

    if current_user.master?
      load_master_dashboard
      return
    end

    @dashboard_tab = if current_user.global_viewer?
      "educational"
    else
      params[:tab] == "educational" ? "educational" : "personal"
    end
    # The first screen brings every chosen radar; the institutional one, only its own.
    @radar_pins = @radar_pins.select { |pin| pin.company && pin.company == @selected_company } if @dashboard_tab == "educational" && !current_user.global_viewer?
    load_personal_dashboard
    load_educational_dashboard if @selected_company
  end

  def select_company
    company = selectable_companies.find_by(id: params[:company_id])

    if company
      cookies[:selected_company_id] = { value: company.id, expires: 7.days.from_now, same_site: :lax }
      redirect_to company_selection_return_path(company), notice: t("app.flashes.company_selected")
    else
      redirect_back(fallback_location: painel_path, alert: t("app.flashes.invalid_company"))
    end
  end

  private

  def load_personal_dashboard
    @registrations_count = current_user.event_participants.count
    @personal_certificates_count = current_user.event_participants
      .joins(event: :certificates)
      .where(approved: true, events: { finished: true })
      .distinct
      .count
    @research_count = current_user.research_projects.count
    @research_portfolios_count = current_user.research_portfolios.count
    @curriculum_items_count = current_user.curriculum_items.count
  end

  def load_educational_dashboard
    company_events = @selected_company.events
    @events_count = company_events.count
    @participants_count = EventParticipant.joins(:event).where(events: { company_id: @selected_company.id }).count
    @certificates_count = Certificate.joins(:event).where(events: { company_id: @selected_company.id }).count
    @upcoming_events = company_events
      .where("end_date >= ?", Time.current.beginning_of_day)
      .order(:start_date)
      .limit(5)
  end

  def company_selection_return_path(company)
    path = params[:return_to].presence
    return painel_path unless path&.start_with?("/") && !path.start_with?("//")

    path.gsub("__company_id__", company.id.to_s)
  end

  def load_master_dashboard
    @users_count = User.count
    @institutions_count = Company.count
    @all_events_count = Event.count
    @all_research_count = ResearchProject.count
    @active_users_count = User.where(active: true).count
    @pending_memberships_count = CompanyUser.where(status: :pending).count
  end
end
