class ApplicationController < ActionController::Base
  include PdfExportable

  SUPPORTED_LOCALES = %w[pt-BR en].freeze
  PERSONAL_AREA_CONTROLLERS = %w[
    journeys journey_profiles journey_categories research_projects research_portfolios
    research_project_updates research_project_update_comments research_contributors
    curriculum_items lattes_imports timeline discover public_profiles follows
    delphi_studies delphi_participants delphi_rounds delphi_statements
    reading_circles reading_circle_participants
    radar_items radar_subscriptions research_project_radar_links
  ].freeze

  around_action :switch_locale
  before_action :configure_permitted_parameters, if: :devise_controller?
  before_action :authenticate_user!
  before_action { Current.user = current_user if user_signed_in? }
  before_action :ensure_active_user!, if: :user_signed_in?
  before_action :redirect_master_from_personal_area!, if: :user_signed_in?
  before_action :store_selected_company
  allow_browser versions: :modern
  before_action :set_page_title
  before_action :set_global_profile_seo
  before_action :load_favorite_navigation_keys, if: :user_signed_in?
  before_action :load_notifications, if: :user_signed_in?
  before_action :load_unread_messages_count, if: :user_signed_in?

  rescue_from CanCan::AccessDenied do
    redirect_back(fallback_location: painel_path, alert: I18n.t("app.flashes.access_denied"))
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name, :zip_code, :address, :address_number, :address_obs, :city, :city_code, :province, :country, :phone, :neighborhood, :photo, :document, :document_type, :receive_news, :receive_course_alerts, :accepted_terms])
    devise_parameter_sanitizer.permit(:account_update, keys: [:name, :zip_code, :address, :address_number, :address_obs, :city, :city_code, :province, :country, :phone, :neighborhood, :photo, :document, :document_type, :receive_news, :receive_course_alerts])
  end

  def store_selected_company
    @selected_company_id = cookies[:selected_company_id]
  end

  def accessible_companies
    return Company.all if current_user&.global_read_access?

    Company
      .active
      .left_outer_joins(:company_users)
      .where(
        "companies.created_by = :user_id OR (company_users.user_id = :user_id AND company_users.status = :accepted)",
        user_id: current_user.id, accepted: "accepted"
      )
      .distinct
  end

  def company_accessible?(company)
    company.present? && accessible_companies.exists?(id: company.id)
  end

  def selectable_companies
    return Company.none unless current_user
    return accessible_companies if current_user.global_read_access?

    current_user.linked_companies
  end

  def selected_company
    @selected_company ||= accessible_companies.find_by(id: cookies[:selected_company_id])
  end

  def institutional_companies
    return accessible_companies if current_user&.global_read_access?
    return accessible_companies unless selected_company

    Company.where(id: selected_company.id)
  end

  def company_in_current_context?(company)
    company.present? && institutional_companies.exists?(id: company.id)
  end

  def require_selected_company!
    requested_company_id = params[:company_id].presence
    @company = if current_user&.global_read_access? && requested_company_id
      accessible_companies.find_by(id: requested_company_id)
    elsif selected_company.nil? && requested_company_id
      accessible_companies.find_by(id: requested_company_id)
    else
      selected_company
    end

    request_matches_context = requested_company_id.blank? || @company&.id == requested_company_id.to_i
    @company = nil unless request_matches_context
    if @company
      if requested_company_id && (current_user&.global_read_access? || cookies[:selected_company_id].blank?)
        cookies[:selected_company_id] = { value: @company.id, expires: 7.days.from_now, same_site: :lax }
      end
      return
    end

    cookies.delete(:selected_company_id) unless requested_company_id
    redirect_to painel_path, alert: I18n.t("app.flashes.select_linked_company")
  end

  def establish_company_context!(company)
    return if company.blank? || current_user&.global_read_access? || selected_company.present?
    return unless company_accessible?(company)

    cookies[:selected_company_id] = { value: company.id, expires: 7.days.from_now, same_site: :lax }
    @selected_company = company
    @selected_company_id = company.id
  end

  def ensure_personal_area!
    return unless current_user&.master?

    redirect_to painel_path, alert: I18n.t("platform_organization.master.personal_area_unavailable")
  end

  helper_method :accessible_companies, :selectable_companies, :company_accessible?, :selected_company,
                :institutional_companies, :company_in_current_context?

  private

  def redirect_master_from_personal_area!
    personal_route = PERSONAL_AREA_CONTROLLERS.include?(controller_name)
    personal_route ||= controller_name == "events" && action_name == "events_public"
    return unless current_user.master? && personal_route

    redirect_to painel_path, alert: I18n.t("platform_organization.master.personal_area_unavailable")
  end

  def switch_locale(&action)
    I18n.with_locale(resolved_locale, &action)
  end

  def resolved_locale
    requested_locale = params[:locale].presence || cookies[:locale].presence
    return requested_locale if SUPPORTED_LOCALES.include?(requested_locale)

    accepted_languages = request.headers["Accept-Language"].to_s.downcase
    return "pt-BR" if accepted_languages.split(",").any? { |language| language.strip.start_with?("pt") }
    return "en" if accepted_languages.split(",").any? { |language| language.strip.start_with?("en") }

    I18n.default_locale
  end

  def ensure_active_user!
    return if current_user.active?

    sign_out current_user
    redirect_to new_user_session_path, alert: I18n.t("app.flashes.inactive_account")
  end

  def set_page_title
    @page_title = I18n.t("app.name")
  end

  def set_global_profile_seo
    @profile_seo_setting = ProfileSeoSetting.current
  end

  def load_favorite_navigation_keys
    @favorite_navigation_keys = current_user.navigation_favorites.pluck(:key).to_set
  end

  def load_notifications
    @unread_notifications_count = current_user.notifications.unread.count
    @recent_notifications = current_user.notifications.recent.limit(20)
  end

  def load_unread_messages_count
    @unread_messages_count = current_user.received_messages.unread.count
  end
end
