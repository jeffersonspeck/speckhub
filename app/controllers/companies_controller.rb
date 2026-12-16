class CompaniesController < ApplicationController
  before_action :set_company, only: %i[show edit update destroy toggle_active transfer_ownership]
  before_action :set_public_company, only: %i[new_membership request_membership]
  before_action :check_user_company_limit, only: %i[new create]

  def index
    @companies = if current_user.global_read_access?
      Company.all
    else
      Company.active
        .left_outer_joins(:company_users)
        .where(
          "companies.created_by = :user_id OR companies.created_by IS NULL OR (company_users.user_id = :user_id AND company_users.status IN (:statuses))",
          user_id: current_user.id,
          statuses: %w[pending accepted]
        )
        .distinct
    end.order(:name)
    if params[:search].present?
      search = "%#{ActiveRecord::Base.sanitize_sql_like(params[:search])}%"
      searchable_columns = if current_user.global_read_access?
        "companies.name ILIKE :search OR companies.email ILIKE :search OR companies.document ILIKE :search OR companies.phone ILIKE :search"
      else
        "companies.name ILIKE :search OR companies.city ILIKE :search"
      end
      @companies = @companies.where(searchable_columns, search: search)
    end
    @companies = @companies.page(params[:page] || 1).per(10)
    @memberships_by_company_id = current_user.company_users
      .where(company_id: @companies.map(&:id))
      .includes(:company_role)
      .index_by(&:company_id)
  end

  def show
    authorize! :read, @company
    @members = @company.company_users.accepted.includes(:user, :company_role).order("users.name")
    @parent_relationships = @company.parent_relationships.accepted.includes(:parent_company)
    @child_relationships = @company.child_relationships.accepted.includes(:child_company)
    @my_membership = @company.company_users.find_by(user: current_user)
  end

  def new_membership
    @company_user = @company.company_users.find_or_initialize_by(user: current_user)
    return redirect_existing_membership if @company_user.persisted? && !@company_user.declined?

    @company_roles = @company.company_roles.active.requestable.ordered
  end

  def request_membership
    @company_user = @company.company_users.find_or_initialize_by(user: current_user)
    return redirect_existing_membership if @company_user.persisted? && !@company_user.declined?

    if @company.created_by.nil?
      @company_user.assign_attributes(
        company_role: CompanyRole.create_system_role_for!(@company),
        status: :accepted,
        initiated_by: :user,
        requested_by: current_user,
        responded_at: Time.current
      )
    else
      @company_user.assign_attributes(
        company_role_id: params.dig(:company_user, :company_role_id),
        status: :pending,
        initiated_by: :user,
        requested_by: current_user,
        responded_at: nil
      )
    end
    @company_roles = @company.company_roles.active.requestable.ordered

    if @company_user.save
      redirect_to membership_request_return_path, notice: t("app.company_users.request_sent")
    else
      render :new_membership, status: :unprocessable_entity
    end
  end

  def new
    @company = Company.new(creator: current_user)
    authorize! :create, @company
  end

  def edit
    authorize! :update, @company
  end

  def create
    @company = Company.new(company_params)
    @company.creator = current_user
    authorize! :create, @company

    if @company.save
      cookies[:selected_company_id] = { value: @company.id, expires: 7.days.from_now, same_site: :lax }
      redirect_to @company, notice: t("notices.created", model: @company)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    authorize! :update, @company

    if @company.update(company_params)
      redirect_to @company, notice: t("notices.updated", model: @company)
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def toggle_active
    authorize! :toggle_active, @company
    @company.update!(active: !@company.active?)
    cookies.delete(:selected_company_id) unless @company.active?
    redirect_to companies_path, notice: @company.active? ? t("app.flashes.company_activated") : t("app.flashes.company_deactivated")
  end

  def destroy
    authorize! :destroy, @company
    @company.destroy!
    cookies.delete(:selected_company_id) if cookies[:selected_company_id].to_i == @company.id
    redirect_to companies_url, notice: t("notices.destroyed", model: @company)
  rescue ActiveRecord::DeleteRestrictionError, ActiveRecord::InvalidForeignKey
    redirect_to companies_url, alert: t("app.flashes.company_delete_restricted")
  end

  def transfer_ownership
    authorize! :transfer_ownership, @company
    new_owner = @company.accepted_company_users.find_by(user_id: params[:new_owner_id])&.user
    return redirect_to(@company, alert: t("app.companies.transfer_ownership.invalid_member")) unless new_owner

    @company.transfer_ownership!(new_owner)
    redirect_to @company, notice: t("app.companies.transfer_ownership.success", name: new_owner.name)
  end

  def quick_create
    return head(:forbidden) unless can?(:create, Company) && PlatformRule.enabled?(:company_creation_enabled)

    company = Company.create(name: params[:name].to_s.strip)
    if company.persisted?
      render json: { id: company.id, text: company.name }
    else
      render json: { error: company.errors.full_messages.to_sentence }, status: :unprocessable_entity
    end
  end

  private

  def check_user_company_limit
    return if current_user.admin? || current_user.master?

    unless PlatformRule.enabled?(:company_creation_enabled)
      redirect_to companies_path, alert: t("app.flashes.company_creation_disabled")
      return
    end

    limit = PlatformRule.integer(:max_companies_per_user)
    return unless current_user.user? && limit.positive? && current_user.created_companies.count >= limit

    redirect_to companies_path, alert: t("app.flashes.company_limit", count: limit)
  end

  def set_company
    @company = accessible_companies.find_by(id: params[:id])
    return if @company

    redirect_to companies_path, alert: t("app.flashes.company_not_found")
  end

  def set_public_company
    @company = Company.active.find(params[:id])
    raise CanCan::AccessDenied if @company.created_by == current_user.id
  end

  def redirect_existing_membership
    redirect_to membership_request_return_path, alert: t("app.company_users.already_exists")
  end

  def membership_request_return_path
    params[:return_to] == discover_path ? discover_path : companies_path
  end

  def company_params
    params.require(:company).permit(
      :name, :email, :phone, :address, :address_number, :address_obs,
      :neighborhood, :city, :city_code, :zip_code, :province, :country,
      :website, :logo, :remove_logo, :document, :document_type, :show_members
    )
  end
end
