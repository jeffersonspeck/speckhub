class CertificateTemplatesController < ApplicationController
  before_action :set_company, only: %i[index new create]
  before_action :set_certificate_template, only: %i[show edit update destroy]

  def index
    authorize! :list, CertificateTemplate.new(company: @company)
    @certificate_templates = @company.certificate_templates.order(:name).page(params[:page]).per(10)

    return unless request.format.pdf?

    rows = @certificate_templates.map { |template| [template.name, template.is_public? ? t("app.common.yes") : t("app.common.no")] }
    export_grid_pdf(
      title: CertificateTemplate.model_name.human(count: 2),
      headers: [CertificateTemplate.human_attribute_name(:name), CertificateTemplate.human_attribute_name(:is_public)],
      rows: rows,
      filename: "modelos_certificado",
      company: @company
    )
  end

  def show
    authorize! :view, @certificate_template
  end

  def new
    @certificate_template = @company.certificate_templates.build(creator: current_user, user: current_user)
    authorize! :create, @certificate_template
  end

  def edit
    authorize! :update, @certificate_template
  end

  def create
    @certificate_template = @company.certificate_templates.build(certificate_template_params)
    @certificate_template.creator = current_user
    @certificate_template.user = current_user
    authorize! :create, @certificate_template

    if @certificate_template.save
      redirect_to @certificate_template, notice: t("notices.created", model: @certificate_template)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    authorize! :update, @certificate_template

    if @certificate_template.update(certificate_template_params)
      redirect_to @certificate_template, notice: t("notices.updated", model: @certificate_template)
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize! :destroy, @certificate_template
    @certificate_template.destroy!
    redirect_to certificate_templates_url, notice: t("notices.destroyed", model: @certificate_template)
  end

  private

  def set_company
    require_selected_company!
  end

  def set_certificate_template
    @certificate_template = CertificateTemplate
      .where(company_id: institutional_companies.select(:id))
      .find_by(id: params[:id])

    establish_company_context!(@certificate_template.company) if @certificate_template
    unless @certificate_template
      redirect_to certificate_templates_path, alert: t("app.flashes.certificate_template_not_found")
      return
    end

    @company = @certificate_template.company
  end

  def certificate_template_params
    params.require(:certificate_template).permit(
      :name, :description, :background_image, :remove_background_image,
      :is_public, :layout_structure
    )
  end
end
