class CompanyRolesController < ApplicationController
  include Reorderable

  before_action :set_company
  before_action :set_company_role, only: %i[edit update destroy toggle move_up move_down]

  def index
    authorize! :list, CompanyRole.new(company: @company)
    @company_roles = @company.company_roles.ordered

    return unless request.format.pdf?

    rows = @company_roles.map { |role| [role.name, role.position.to_s, role.active? ? t("app.common.active") : t("app.common.inactive")] }
    export_grid_pdf(
      title: t("app.company_roles.title"),
      headers: [CompanyRole.human_attribute_name(:name), CompanyRole.human_attribute_name(:position), CompanyRole.human_attribute_name(:active)],
      rows: rows,
      filename: "cargos",
      company: @company
    )
  end

  def new
    @company_role = @company.company_roles.build(position: @company.company_roles.maximum(:position).to_i + 1)
    authorize! :create, @company_role
  end

  def create
    @company_role = @company.company_roles.build(company_role_params)
    authorize! :create, @company_role

    if @company_role.save
      redirect_to company_roles_path, notice: t("app.company_roles.created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize! :update, @company_role
  end

  def update
    authorize! :update, @company_role

    if @company_role.update(company_role_params)
      redirect_to company_roles_path, notice: t("app.company_roles.updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def toggle
    authorize! :update, @company_role
    @company_role.update!(active: !@company_role.active?)
    redirect_to company_roles_path, notice: t("app.company_roles.updated")
  end

  def move_up
    authorize! :update, @company_role
    reorder_by(scope: @company.company_roles.ordered, record: @company_role, field: :position, offset: -1)
    redirect_to company_roles_path, notice: t("app.common.order_updated")
  end

  def move_down
    authorize! :update, @company_role
    reorder_by(scope: @company.company_roles.ordered, record: @company_role, field: :position, offset: 1)
    redirect_to company_roles_path, notice: t("app.common.order_updated")
  end

  def destroy
    authorize! :destroy, @company_role

    if @company_role.destroy
      redirect_to company_roles_path, notice: t("app.company_roles.destroyed")
    else
      redirect_to company_roles_path, alert: @company_role.errors.full_messages.to_sentence
    end
  end

  private

  def set_company
    require_selected_company!
  end

  def set_company_role
    @company_role = @company.company_roles.find(params[:id])
  end

  def company_role_params
    params.require(:company_role).permit(:name, :position, :active)
  end
end
