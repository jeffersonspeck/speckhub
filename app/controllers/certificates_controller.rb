class CertificatesController < ApplicationController
  skip_before_action :authenticate_user!, only: %i[validate lookup]
  before_action :set_company_for_index, only: :index
  before_action :ensure_personal_area!, only: :mine
  before_action :set_event, only: %i[new create]
  before_action :set_certificate, only: %i[show edit update destroy]
  before_action :ensure_event_manager!, only: %i[new create edit update destroy]

  def index
    @certificates = Certificate
      .includes(:event, :certificate_template)
      .joins(:event)
      .where(events: { company_id: @company.id })
      .order(issued_at: :desc)
      .page(params[:page])
      .per(10)

    return unless request.format.pdf?

    rows = @certificates.map { |certificate| [certificate.event.name, certificate.certificate_template.name, certificate.issued_at ? I18n.l(certificate.issued_at, format: :short) : ""] }
    export_grid_pdf(
      title: t("app.certificates.title"),
      headers: [t("app.certificates.event"), t("app.certificates.template"), t("app.certificates.configured_at")],
      rows: rows,
      filename: "certificados",
      company: @company
    )
  end
  def mine
    @participations = current_user.event_participants
      .joins(:event)
      .includes(event: %i[company certificates])
      .where(approved: true, events: { finished: true })
      .where(event_id: Certificate.select(:event_id))
      .order("events.end_date DESC")
      .page(params[:page])
      .per(15)
  end


  def show
    authorize! :view, @certificate
  end

  def new
    unless @event.finished?
      redirect_to event_path(@event), alert: t("app.flashes.finish_event_for_certificate")
      return
    end

    existing = @event.certificates.first
    if existing
      redirect_to certificate_path(existing), notice: t("app.flashes.certificate_already_configured")
      return
    end

    @certificate = @event.certificates.build
    @certificate_templates = @event.company.certificate_templates.order(:name)
    authorize! :create, @certificate
  end

  def create
    @certificate = @event.certificates.build(certificate_params)
    @certificate_templates = @event.company.certificate_templates.order(:name)
    authorize! :create, @certificate

    if @certificate.save
      redirect_to event_certificate_path(@event, @certificate), notice: t("app.flashes.certificate_configured")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @certificate_templates = @event.company.certificate_templates.order(:name)
  end

  def update
    @certificate_templates = @event.company.certificate_templates.order(:name)

    if @certificate.update(certificate_params)
      redirect_to certificate_path(@certificate), notice: t("app.flashes.certificate_updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @certificate.destroy!
    redirect_to certificates_path, notice: t("app.flashes.certificate_deleted")
  end

  def validate
    validation = Certificate.find_validation(params[:token])
    @certificate, @participant = validation if validation
    @valid = @certificate.present? && @participant.present? && @participant.approved? && @certificate.event.finished?
    render :validate, status: (@valid ? :ok : :not_found)
  end

  def lookup
    token = params[:certificate_key].to_s.strip
    validation = Certificate.find_validation(token)
    certificate, participant = validation if validation

    if certificate && participant &&
       normalized_document(participant.document) == normalized_document(params[:document_number]) &&
       participant.approved? && certificate.event.finished?
      redirect_to validate_certificate_path(token: token)
    else
      @valid = false
      flash.now[:alert] = t("app.certificates.lookup_invalid")
      render :validate, status: :not_found
    end
  end

  private

  def normalized_document(value)
    value.to_s.upcase.gsub(/[^A-Z0-9]/, "")
  end

  def set_company_for_index
    require_selected_company!
  end

  def set_event
    @event = Event.where(company_id: institutional_companies.select(:id)).find_by(id: params[:event_id])
    establish_company_context!(@event.company) if @event
    return if @event

    redirect_to painel_path, alert: t("app.flashes.event_not_found")
  end

  def set_certificate
    @certificate = Certificate
      .joins(:event)
      .where(events: { company_id: institutional_companies.select(:id) })
      .find_by(id: params[:id])

    establish_company_context!(@certificate.event.company) if @certificate
    if @certificate.nil? || (params[:event_id].present? && params[:event_id].to_i != @certificate.event_id)
      redirect_to certificates_path, alert: t("app.flashes.certificate_not_found")
      return
    end

    @event = @certificate.event
    @company = @event.company
  end

  def ensure_event_manager!
    return if @event && (current_user.admin? || current_user.master? || @event.created_by == current_user.id ||
      current_user.company_permission?(@event.company, "certificates", :edit))

    raise CanCan::AccessDenied
  end

  def certificate_params
    params.require(:certificate).permit(
      :certificate_template_id, :name, :certificate_subtitle,
      :certificate_description, :custom_message
    )
  end
end
