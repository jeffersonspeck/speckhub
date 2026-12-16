class EventParticipantsController < ApplicationController
  before_action :set_company_for_index, only: :index
  before_action :set_event, except: :index
  before_action :set_participant, only: %i[show edit update destroy generate_certificate upload_attachments remove_attachment toggle_approval]
  before_action :ensure_event_open_for_registration, only: %i[new create]

  FONT_STYLES = {
    "normal" => :normal,
    "italic" => :italic,
    "bold" => :bold,
    "bold italic" => :bold_italic
  }.freeze

  def index
    events = managed_events_scope
    @participants = EventParticipant.includes(:event).where(event: events)

    if params[:search].present?
      search = "%#{ActiveRecord::Base.sanitize_sql_like(params[:search])}%"
      @participants = @participants.where(
        "event_participants.name ILIKE :search OR event_participants.document ILIKE :search OR event_participants.email ILIKE :search OR event_participants.phone ILIKE :search",
        search: search
      )
    end

    @participants = @participants.order(created_at: :desc).page(params[:page]).per(10)

    return unless request.format.pdf?

    rows = @participants.map { |participant| [participant.name, participant.event.name, participant.approved? ? t("app.participants.approved_short") : t("app.participants.pending")] }
    export_grid_pdf(
      title: t("app.participants.title"),
      headers: [t("app.certificates.participant"), t("app.certificates.event"), t("app.companies.status")],
      rows: rows,
      filename: "inscricoes",
      company: selected_company
    )
  end

  def show
    ensure_participant_access!
    @company = @event.company
  end

  def new
    existing = @event.event_participants.find_by(user: current_user)
    if existing
      redirect_to event_event_participant_path(@event, existing), notice: t("app.flashes.already_registered")
      return
    end

    @participant = @event.event_participants.build(
      user: current_user,
      name: current_user.name,
      document: current_user.document,
      document_type: current_user.document_type,
      phone: current_user.phone,
      email: current_user.email
    )
    authorize! :create, @participant
  end

  def create
    @participant = @event.event_participants.build(participant_params)
    @participant.user = current_user
    @participant.name = current_user.name
    @participant.document = current_user.document
    @participant.document_type = current_user.document_type
    authorize! :create, @participant

    if @participant.save
      redirect_to event_event_participant_path(@event, @participant), notice: t("app.flashes.registration_created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    ensure_participant_access!
    authorize! :update, @participant
  end

  def update
    ensure_participant_access!
    authorize! :update, @participant

    if @participant.update(participant_params)
      redirect_to event_event_participant_path(@event, @participant), notice: t("app.flashes.registration_updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    ensure_participant_access!
    authorize! :destroy, @participant

    if @participant.user == current_user && @event.finished?
      redirect_to event_event_participant_path(@event, @participant), alert: t("app.flashes.registration_cancel_closed")
      return
    end

    @participant.destroy!
    redirect_to participant_return_path, notice: t("app.flashes.registration_deleted")
  end

  def toggle_approval
    ensure_event_manager!

    if @participant.update(approved: !@participant.approved?)
      redirect_to event_event_participant_path(@event, @participant), notice: @participant.approved? ? t("app.flashes.registration_approved") : t("app.flashes.approval_removed")
    else
      redirect_to event_event_participant_path(@event, @participant), alert: @participant.errors.full_messages.to_sentence
    end
  end

  def upload_attachments
    ensure_participant_access!
    authorize! :upload_attachments, @participant

    if @participant.approved? && !event_manager?
      redirect_to event_event_participant_path(@event, @participant), alert: t("app.flashes.approved_no_new_attachments")
      return
    end

    uploaded_files = params.dig(:event_participant, :attachments)
    if uploaded_files.present? && @participant.add_attachments(uploaded_files)
      redirect_to event_event_participant_path(@event, @participant), notice: t("app.flashes.attachments_uploaded")
    else
      redirect_to event_event_participant_path(@event, @participant), alert: t("app.flashes.attachments_failed")
    end
  end

  def remove_attachment
    ensure_participant_access!
    authorize! :remove_attachment, @participant

    if @participant.approved? && !event_manager?
      render json: { success: false, message: t("app.flashes.approved_no_remove_attachments") }, status: :unprocessable_entity
      return
    end

    # Matched by file name: bucket links are signed and change on every page load.
    wanted = params[:file_identifier].presence || File.basename(URI.parse(params[:file_url].to_s).path.to_s)
    uploader = @participant.attachments.find { |attachment| attachment.identifier.to_s == wanted.to_s }
    unless uploader
      render json: { success: false, message: t("app.flashes.file_not_found") }, status: :not_found
      return
    end

    stored_attachments = Array(@participant[:attachments])
    remaining = stored_attachments.reject { |identifier| identifier.to_s == uploader.identifier.to_s }
    @participant.update_column(:attachments, remaining)
    uploader.remove!

    render json: { success: true, message: t("app.flashes.file_removed") }
  end

  def generate_certificate
    ensure_participant_access!
    authorize! :generate_certificate, @participant

    unless current_user.admin? || current_user.master? || PlatformRule.enabled?(:certificate_issuance_enabled)
      redirect_to event_event_participant_path(@event, @participant), alert: t("app.flashes.certificate_issuance_disabled")
      return
    end

    unless @event.finished?
      redirect_to event_event_participant_path(@event, @participant), alert: t("app.flashes.certificate_after_event")
      return
    end

    unless @participant.approved?
      redirect_to event_event_participant_path(@event, @participant), alert: t("app.flashes.certificate_requires_approval")
      return
    end

    unless @event.certificates.exists?
      redirect_to event_event_participant_path(@event, @participant), alert: t("app.flashes.certificate_not_configured")
      return
    end

    pdf = generate_certificate_pdf
    send_data pdf.render, filename: "certificado_#{@participant.id}.pdf", type: "application/pdf", disposition: "inline"
  end

  private

  def set_company_for_index
    require_selected_company!
  end

  def set_event
    institutional_events = Event.where(company_id: institutional_companies.select(:id))
    public_events = Event.where(public: true, published: true)
    @event = institutional_events.or(public_events).find_by(id: params[:event_id])
    establish_company_context!(@event.company) if @event
    return if @event

    redirect_to painel_path, alert: t("app.flashes.event_not_found")
  end

  def set_participant
    @participant = @event&.event_participants&.find_by(id: params[:id])
    return if @participant

    redirect_to painel_path, alert: t("app.flashes.registration_not_found")
  end

  def ensure_event_open_for_registration
    unless current_user.admin? || current_user.master? || PlatformRule.enabled?(:event_registration_enabled)
      redirect_to event_path(@event), alert: t("app.flashes.registration_disabled")
      return
    end

    return if @event&.open_for_registration?

    redirect_to event_path(@event), alert: t("app.flashes.registration_not_open")
  end

  def ensure_participant_access!
    return if current_user&.global_viewer? || @participant&.user == current_user || event_manager?

    raise CanCan::AccessDenied
  end

  def ensure_event_manager!
    raise CanCan::AccessDenied unless event_manager?
  end

  def event_manager?
    return false unless @event && current_user

    current_user.admin? || current_user.master? || @event.created_by == current_user.id ||
      current_user.company_permission?(@event.company, "event_participants", :edit)
  end
  helper_method :event_manager?

  def managed_events_scope
    return @company.events if current_user.global_read_access? || @company.created_by == current_user.id ||
      current_user.company_permission?(@company, "event_participants", :list)

    events = @company.events.where(created_by: current_user.id)
    raise CanCan::AccessDenied unless events.exists?

    events
  end

  def participant_return_path
    event_manager? ? event_participants_path : event_path(@event)
  end

  def participant_params
    params.require(:event_participant).permit(:phone, :email)
  end

  def generate_certificate_pdf
    certificate = @event.certificates.includes(:certificate_template).first!
    template = certificate.certificate_template
    token = certificate.validation_token_for(@participant)
    validation_url = validate_certificate_url(token: token)
    layout = template.layout_structure.is_a?(String) ? JSON.parse(template.layout_structure) : template.layout_structure
    layout ||= {}

    pdf = Prawn::Document.new(page_size: [1754, 1240], margin: 0)
    render_background(pdf, template)
    render_company_logo(pdf, layout)

    layout.each do |key, properties|
      next if key == "qrcode" || key.start_with?("signature_") || key == "logo"
      next unless properties.is_a?(Hash) && properties["x"] && properties["y"]

      render_certificate_text(pdf, key, properties, certificate, validation_url, token)
    end

    if layout["qrcode"].is_a?(Hash)
      qr_properties = layout["qrcode"]
      qr = RQRCode::QRCode.new(validation_url)
      qr_img = StringIO.new(qr.as_png(size: qr_properties["width"] || 180).to_s)
      pdf.image qr_img,
                at: [qr_properties["x"] || 0, 1240 - (qr_properties["y"] || 0)],
                width: qr_properties["width"] || 180
    end

    pdf
  end

  def render_background(pdf, template)
    return unless template.background_image.present?

    # The file may live in the Google bucket: work on a local copy.
    CloudStorage.with_local_file(template.background_image) do |image_path|
      img_width, img_height = FastImage.size(image_path)
      next unless img_width && img_height

      scale = [1754.0 / img_width, 1240.0 / img_height].min
      width = img_width * scale
      height = img_height * scale
      pdf.image image_path, at: [(1754 - width) / 2, 1240 - ((1240 - height) / 2)], width: width, height: height
    end
  end

  def render_company_logo(pdf, layout)
    logo = @event.company&.logo
    properties = layout["logo"]
    return unless logo.present? && properties.is_a?(Hash)

    CloudStorage.with_local_file(logo) do |logo_path|
      img_width, img_height = FastImage.size(logo_path)
      next unless img_width && img_height

      max_width = properties["width"] || 200
      max_height = properties["height"] || 100
      scale = [max_width.to_f / img_width, max_height.to_f / img_height].min
      width = img_width * scale
      height = img_height * scale
      x = (properties["x"] || 0) + ((max_width - width) / 2)
      y = 1240 - (properties["y"] || 0) - ((max_height - height) / 2)
      pdf.image logo_path, at: [x, y], width: width, height: height
    end
  end

  def render_certificate_text(pdf, key, properties, certificate, validation_url, token)
    value = case key
    when "certificate_number" then "ID: #{token}"
    when "reference_number" then "Certificado nº: #{certificate.id}"
    when "certificate_title" then certificate.name.presence || certificate.certificate_template.name
    when "participant_name" then "Participante: #{@participant.name}"
    when "event_date" then "No dia #{I18n.l(@event.start_date, format: :long)}"
    when "event_name" then @event.name
    when "total_hours" then "Total de #{@event.total_hours} horas"
    when "certificate_url", "validation_link" then validation_url
    when "instructors" then "Ministrado por #{@event.speaker}"
    when "institution_name" then @event.company.name
    when "certificate_subtitle" then certificate.certificate_subtitle
    when "certificate_description" then certificate.certificate_description
    when "city_state" then "#{@event.city}, #{@event.province}"
    when "custom_message" then certificate.custom_message
    else key.humanize
    end

    value = ActionView::Base.full_sanitizer.sanitize(value.to_s)
    pdf.fill_color(properties["color"].to_s.delete("#").presence || "000000")
    font_family = %w[Helvetica Times-Roman Courier].include?(properties["font_family"]) ? properties["font_family"] : "Helvetica"
    pdf.font font_family, style: FONT_STYLES[properties["font_style"]] || :normal
    options = {
      at: [properties["x"], 1240 - properties["y"]],
      size: properties["font_size"] || 14,
      align: properties["text_align"]&.to_sym || :left,
      width: properties["width"] || 1000
    }
    options[:height] = properties["height"] if properties["height"].present?
    pdf.text_box value.to_s, **options
  end
end
