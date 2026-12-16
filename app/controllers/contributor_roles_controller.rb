class ContributorRolesController < ApplicationController
  include Reorderable

  before_action :authorize_admin!, except: :quick_create
  before_action :set_contributor_role, only: %i[edit update destroy toggle move_up move_down]

  def index
    @contributor_roles = ContributorRole.ordered
  end

  def new
    @contributor_role = ContributorRole.new(active: true)
  end

  def create
    @contributor_role = ContributorRole.new(contributor_role_params)
    if @contributor_role.save
      redirect_to contributor_roles_path, notice: t("admin.contributor_roles.created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @contributor_role.update(contributor_role_params)
      redirect_to contributor_roles_path, notice: t("admin.contributor_roles.updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @contributor_role.destroy
      redirect_to contributor_roles_path, notice: t("admin.contributor_roles.destroyed")
    else
      redirect_to contributor_roles_path, alert: t("admin.contributor_roles.in_use")
    end
  end

  def toggle
    @contributor_role.update!(active: !@contributor_role.active?)
    redirect_to contributor_roles_path, notice: t("admin.contributor_roles.updated")
  end

  def move_up
    reorder_by(scope: ContributorRole.ordered, record: @contributor_role, field: :position, offset: -1)
    redirect_to contributor_roles_path, notice: t("app.common.order_updated")
  end

  def move_down
    reorder_by(scope: ContributorRole.ordered, record: @contributor_role, field: :position, offset: 1)
    redirect_to contributor_roles_path, notice: t("app.common.order_updated")
  end

  def quick_create
    return head(:forbidden) unless can?(:create, ContributorRole)

    role = ContributorRole.create(name: params[:name].to_s.strip)
    if role.persisted?
      render json: { id: role.id, text: role.name }
    else
      render json: { error: role.errors.full_messages.to_sentence }, status: :unprocessable_entity
    end
  end

  private

  def authorize_admin!
    authorize! :manage, ContributorRole
  end

  def set_contributor_role
    @contributor_role = ContributorRole.find(params[:id])
  end

  def contributor_role_params
    params.require(:contributor_role).permit(:name, :position, :active)
  end
end
