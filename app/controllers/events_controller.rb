class EventsController < ApplicationController
  before_action :set_company, only: %i[index new create]
  before_action :set_event, only: %i[show edit update destroy toggle_publish toggle_finish]
  before_action :check_user_event_limit, only: %i[new create]

  def toggle_publish
    authorize! :toggle_publish, @event

    if @event.update(published: !@event.published?)
      render json: { success: true, published: @event.published? }
    else
      render json: { success: false, error: t("app.flashes.event_status_failed") }, status: :unprocessable_entity
    end
  end

  def toggle_finish
    authorize! :toggle_finish, @event

    if @event.update(finished: !@event.finished?)
      render json: { success: true, finished: @event.finished? }
    else
      render json: { success: false, error: t("app.flashes.event_status_failed") }, status: :unprocessable_entity
    end
  end

  def index
    authorize! :list, Event.new(company: @company)

    @events = @company.events.where.not(id: EventEvent.select(:sub_event_id))

    if params[:start_date].present? && params[:end_date].present?
      @events = @events.where("start_date >= ? AND end_date <= ?", params[:start_date], params[:end_date])
    elsif params[:start_date].present?
      @events = @events.where("start_date >= ?", params[:start_date])
    elsif params[:end_date].present?
      @events = @events.where("end_date <= ?", params[:end_date])
    end

    if params[:search].present?
      search = "%#{ActiveRecord::Base.sanitize_sql_like(params[:search])}%"
      @events = @events.where(
        "name ILIKE :search OR venue_name ILIKE :search OR city ILIKE :search OR province ILIKE :search OR contact_phone ILIKE :search",
        search: search
      )
    end

    @events = @events.order(:start_date).page(params[:page]).per(15)

    return unless request.format.pdf?

    rows = @events.map { |event| [event.name, event.venue_name, event.start_date&.to_date&.then { |date| I18n.l(date, format: :default) }, event.end_date&.to_date&.then { |date| I18n.l(date, format: :default) }] }
    export_grid_pdf(
      title: t("app.navigation.events"),
      headers: [Event.human_attribute_name(:name), t("app.events.venue"), t("app.events.start_date"), t("app.events.end_date")],
      rows: rows,
      filename: "eventos",
      company: @company
    )
  end

  def events_public
    @events = Event.where(public: true, published: true, finished: false)

    if params[:start_date].present? && params[:end_date].present?
      @events = @events.where("start_date >= ? AND end_date <= ?", params[:start_date], params[:end_date])
    elsif params[:start_date].present?
      @events = @events.where("start_date >= ?", params[:start_date])
    elsif params[:end_date].present?
      @events = @events.where("end_date <= ?", params[:end_date])
    end

    if params[:search].present?
      search = "%#{ActiveRecord::Base.sanitize_sql_like(params[:search])}%"
      @events = @events.where(
        "name ILIKE :search OR venue_name ILIKE :search OR city ILIKE :search OR province ILIKE :search OR contact_phone ILIKE :search",
        search: search
      )
    end

    @events = @events.order(:start_date).page(params[:page]).per(15)
  end

  def show
    authorize! :view, @event
    @company = @event.company
  end

  def new
    @event = @company.events.build(creator: current_user)
    authorize! :create, @event
  end

  def edit
    authorize! :update, @event
    @company = @event.company
  end

  def create
    @event = @company.events.build(event_params.except(:subevents_json))
    @event.creator = current_user
    authorize! :create, @event

    if @event.save
      @event.subevents_json = event_params[:subevents_json] if event_params[:subevents_json].present?
      redirect_to company_events_path(@company), notice: t("notices.created", model: @event)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    authorize! :update, @event
    @company = @event.company

    if @event.update(event_params.except(:subevents_json))
      @event.subevents_json = event_params[:subevents_json] if event_params[:subevents_json].present?
      redirect_to event_path(@event), notice: t("app.flashes.event_updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def event_details
    @event = Event.find_by!(id: params[:id], public: true, published: true)
  end

  def destroy
    authorize! :destroy, @event
    @company = @event.company

    if @event.destroy
      respond_to do |format|
        format.html { redirect_to company_events_path(@company), notice: t("app.flashes.event_deleted") }
        format.json { render json: { success: true } }
      end
    else
      respond_to do |format|
        format.html { redirect_to company_events_path(@company), alert: @event.errors.full_messages.join(", ") }
        format.json { render json: { success: false, error: @event.errors.full_messages.join(", ") }, status: :unprocessable_entity }
      end
    end
  end

  private

  def set_company
    require_selected_company!
  end

  def set_event
    institutional_events = Event.where(company_id: institutional_companies.select(:id))
    public_events = Event.where(public: true, published: true)
    @event = institutional_events.or(public_events).find_by(id: params[:id])
    establish_company_context!(@event.company) if @event

    if @event.nil? || (params[:company_id].present? && params[:company_id].to_i != @event.company_id)
      redirect_to painel_path, alert: t("app.flashes.event_not_found")
    end
  end

  def check_user_event_limit
    return unless @company
    return if current_user.admin? || current_user.master?

    unless PlatformRule.enabled?(:event_creation_enabled)
      redirect_to company_events_path(@company), alert: t("app.flashes.event_creation_disabled")
      return
    end

    limit = PlatformRule.integer(:max_events_per_company)
    if current_user.user? && limit.positive? && @company.events.count >= limit
      redirect_to company_events_path(@company), alert: t("app.flashes.event_limit", count: limit)
    end
  end

  def event_params
    params.require(:event).permit(
      :name, :description, :start_date, :end_date, :venue_name, :zip_code,
      :address, :address_number, :address_obs, :neighborhood, :city, :city_code,
      :province, :country, :contact_email, :contact_phone, :is_online, :online_link,
      :total_hours, :speaker, :value, :public, :individual_certificate, :child,
      :user_authenticated, :multiple, :latitude, :longitude, :banner,
      :individual_subscribe, :need_files, :files_text, :subevents_json
    )
  end
end
