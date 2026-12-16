class UsersController < ApplicationController
  load_and_authorize_resource except: %i[lock_unlock toggle_active]
  load_resource only: %i[lock_unlock toggle_active]
  before_action :ensure_user_data_manager!, only: %i[edit update destroy lock_unlock toggle_active]
  respond_to :html, :json

  def index
    users = User.order(:name, :email)

    if params[:q].present?
      search = "%#{ActiveRecord::Base.sanitize_sql_like(params[:q])}%"
      users = users.where(
        "users.name ILIKE :search OR users.email ILIKE :search OR users.document ILIKE :search",
        search: search
      )
    end

    @users = users.page(params[:page]).per(45)

    return unless request.format.pdf?

    rows = @users.map { |user| [user.name.to_s, user.email, t("roles.#{user.role}"), user.active? ? t("app.users.active") : t("app.users.inactive")] }
    export_grid_pdf(
      title: t("app.navigation.users"),
      headers: [User.human_attribute_name(:name), User.human_attribute_name(:email), User.human_attribute_name(:role), t("app.common.status", default: "Status")],
      rows: rows,
      filename: "usuarios",
      company: nil
    )
  end

  def update
    @user = User.find(params[:id])
    pars = user_params.to_h
      
    if pars['password'].blank?
      pars.reject! { |p| %w[password password_confirmation].include?(p) }
    end
  
    if @user.update(pars)
      redirect_to users_path, notice: t("app.flashes.user_updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def lock_unlock
    authorize! :update, @user
    @user.locked_at = @user.locked_at ? nil : Time.zone.now
    @user.save
    redirect_to action: :index
  end

  def toggle_active
    if @user == current_user || (current_user.master? && (@user.admin? || @user.master?))
      redirect_to users_path, alert: t("app.flashes.privileged_user")
      return
    end

    authorize! :toggle_active, @user
    @user.update!(active: !@user.active?)
    redirect_to users_path, notice: @user.active? ? t("app.flashes.user_activated") : t("app.flashes.user_deactivated")
  end

  def destroy
    @user = User.find(params[:id])
    if @user.destroy
      redirect_to users_path, notice: t("app.flashes.user_deleted")
    else
      redirect_to users_path, alert: t("app.flashes.user_delete_failed")
    end
  end  

  def show
    if params[:id] == 'sign_out'
      redirect_to root_path, alert: t("app.flashes.invalid_action")
      return
    end
    
    @user = User.find(params[:id])    
  end

  private

  def ensure_user_data_manager!
    raise CanCan::AccessDenied unless current_user.admin? || current_user.master?
  end

  protected

  def user_params
    params.require(:user).permit!
  end
end
