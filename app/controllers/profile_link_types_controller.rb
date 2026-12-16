class ProfileLinkTypesController < ApplicationController
  include Reorderable

  before_action :authorize_admin!
  before_action :set_profile_link_type, only: %i[edit update destroy toggle move_up move_down]

  def index
    @profile_link_types = ProfileLinkType.ordered
  end

  def new
    @profile_link_type = ProfileLinkType.new(active: true)
  end

  def create
    @profile_link_type = ProfileLinkType.new(profile_link_type_params)
    if @profile_link_type.save
      redirect_to profile_link_types_path, notice: t("admin.profile_link_types.created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @profile_link_type.update(profile_link_type_params)
      redirect_to profile_link_types_path, notice: t("admin.profile_link_types.updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @profile_link_type.destroy
      redirect_to profile_link_types_path, notice: t("admin.profile_link_types.destroyed")
    else
      redirect_to profile_link_types_path, alert: t("admin.profile_link_types.in_use")
    end
  end

  def toggle
    @profile_link_type.update!(active: !@profile_link_type.active?)
    redirect_to profile_link_types_path, notice: t("admin.profile_link_types.updated")
  end

  def move_up
    reorder_by(scope: ProfileLinkType.ordered, record: @profile_link_type, field: :position, offset: -1)
    redirect_to profile_link_types_path, notice: t("app.common.order_updated")
  end

  def move_down
    reorder_by(scope: ProfileLinkType.ordered, record: @profile_link_type, field: :position, offset: 1)
    redirect_to profile_link_types_path, notice: t("app.common.order_updated")
  end

  private

  def authorize_admin!
    authorize! :manage, ProfileLinkType
  end

  def set_profile_link_type
    @profile_link_type = ProfileLinkType.find(params[:id])
  end

  def profile_link_type_params
    params.require(:profile_link_type).permit(:name, :icon_class, :placeholder, :position, :active)
  end
end
