class CompanyUsersController < ApplicationController
  before_action :set_selected_company, only: %i[index new create]
  before_action :set_company_user, only: %i[show edit update destroy accept decline request_ownership approve_ownership reject_ownership]

  def index
    authorize! :list, CompanyUser.new(company: @company)
    @company_users = @company.company_users.accepted
      .includes(:user, :company_role)
      .order(created_at: :desc)
      .page(params[:page]).per(10)
    @pending_requests = @company.company_users.pending
      .where(initiated_by: "user")
      .includes(:user, :company_role)
      .order(created_at: :desc)

    return unless request.format.pdf?

    rows = @company_users.map do |membership|
      [membership.user.name, membership.role.to_s, t("app.company_users.statuses.#{membership.status}"), t("app.company_users.origins.#{membership.initiated_by}")]
    end
    export_grid_pdf(
      title: t("app.company_users.members_title"),
      headers: [CompanyUser.human_attribute_name(:user), CompanyUser.human_attribute_name(:role), CompanyUser.human_attribute_name(:status), t("app.company_users.origin")],
      rows: rows,
      filename: "membros",
      company: @company
    )
  end

  def requests
    managed_company_ids = (current_user.admin? || current_user.master?) ? Company.select(:id) : current_user.created_companies.select(:id)
    @institution_requests = CompanyUser.pending
      .where(initiated_by: "user", company_id: managed_company_ids)
      .includes(:user, :company, :company_role)
      .order(created_at: :desc)
    @ownership_requests = CompanyUser.where(requests_ownership: true, company_id: managed_company_ids)
      .includes(:user, :company, :company_role)
      .order(created_at: :desc)
  end

  def mine
    @company = selected_company
    @can_manage_memberships = @company && can?(:list, CompanyUser.new(company: @company))
    @pending_requests = CompanyUser.none
    return unless @can_manage_memberships

    @pending_requests = @company.company_users.pending
      .where(initiated_by: :user)
      .includes(:user, :company_role)
      .order(created_at: :desc)
  end

  def show; end

  def new
    @company_user = @company.company_users.build
    authorize! :create, @company_user
    load_form_options
  end

  def edit
    authorize! :update, @company_user
    load_form_options
  end

  def create
    @company_user = @company.company_users.build(company_user_params)
    @company_user.assign_attributes(status: :pending, initiated_by: :institution, requested_by: current_user)
    authorize! :create, @company_user
    load_form_options

    if @company_user.save
      redirect_to company_users_path, notice: t("app.company_users.invitation_sent")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    authorize! :update, @company_user
    load_form_options

    if @company_user.update(company_role_params)
      redirect_to company_users_path, notice: t("app.company_users.role_updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def accept
    ensure_membership_responder!
    @company_user.accept!
    redirect_to membership_return_path, notice: t("app.company_users.accepted")
  end

  def decline
    ensure_membership_responder!
    @company_user.decline!
    redirect_to membership_return_path, notice: t("app.company_users.declined")
  end

  def destroy
    ensure_membership_participant!
    @company_user.destroy!
    redirect_to membership_return_path, notice: t("app.company_users.removed")
  end

  def request_ownership
    raise CanCan::AccessDenied unless @company_user.user_id == current_user.id

    @company_user.request_ownership!
    redirect_to company_path(@company), notice: t("app.company_users.ownership_requested")
  end

  def approve_ownership
    authorize! :approve_ownership, @company_user
    @company_user.approve_ownership!
    redirect_to requests_company_users_path, notice: t("app.company_users.ownership_approved")
  end

  def reject_ownership
    authorize! :reject_ownership, @company_user
    @company_user.reject_ownership!
    redirect_to requests_company_users_path, notice: t("app.company_users.ownership_rejected")
  end

  private

  def set_selected_company
    require_selected_company!
  end

  def set_company_user
    @company_user = CompanyUser.includes(:company, :company_role, :user).find_by(id: params[:id])
    @company = @company_user&.company
    return if @company_user && membership_visible_to_current_user?

    redirect_to companies_path, alert: t("app.company_users.not_found")
  end

  def membership_visible_to_current_user?
    current_user.global_read_access? || @company_user.user_id == current_user.id || @company.created_by == current_user.id ||
      current_user.company_permission?(@company, "company_users", :view)
  end

  def ensure_membership_responder!
    allowed = if @company_user.awaiting_user?
      @company_user.user_id == current_user.id
    else
      current_user.admin? || current_user.master? || @company.created_by == current_user.id ||
        current_user.company_permission?(@company, "company_users", :edit)
    end
    raise CanCan::AccessDenied unless allowed
  end

  def ensure_membership_participant!
    allowed = current_user.admin? || current_user.master? || @company_user.user_id == current_user.id || @company.created_by == current_user.id ||
      current_user.company_permission?(@company, "company_users", :delete)
    raise CanCan::AccessDenied unless allowed
  end

  def load_form_options
    @company_roles = @company.company_roles
      .where(active: true, requestable: true).or(@company.company_roles.where(id: @company_user.company_role_id))
      .ordered
  end

  def company_user_params
    params.require(:company_user).permit(:user_id, :company_role_id)
  end

  def company_role_params
    params.require(:company_user).permit(:company_role_id)
  end

  def membership_return_path
    return discover_path if params[:return_to] == discover_path

    @company_user.user_id == current_user.id ? mine_company_users_path : company_users_path
  end
end
