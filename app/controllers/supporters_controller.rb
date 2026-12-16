class SupportersController < ApplicationController
  include Reorderable

  before_action :authorize_admin!
  before_action :set_supporter, only: %i[edit update destroy toggle move_up move_down]

  def index
    @supporters = Supporter.with_attached_logo.ordered
  end

  def new
    @supporter = Supporter.new(position: Supporter.next_position)
  end

  def create
    @supporter = Supporter.new(supporter_params)
    if @supporter.save
      redirect_to supporters_path, notice: t("admin.supporters.created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @supporter.update(supporter_params)
      @supporter.logo.purge_later if remove_logo?
      redirect_to supporters_path, notice: t("admin.supporters.updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @supporter.destroy!
    redirect_to supporters_path, notice: t("admin.supporters.destroyed")
  end

  def toggle
    @supporter.update!(active: !@supporter.active?)
    redirect_to supporters_path, notice: t("admin.supporters.updated")
  end

  def move_up
    move(-1)
  end

  def move_down
    move(1)
  end

  private

  def authorize_admin!
    authorize! :manage, Supporter
  end

  def set_supporter
    @supporter = Supporter.find(params[:id])
  end

  def move(offset)
    reorder_by(scope: Supporter.ordered, record: @supporter, field: :position, offset: offset)
    redirect_to supporters_path, notice: t("app.common.order_updated")
  end

  def remove_logo?
    params[:supporter][:remove_logo] == "1" && params[:supporter][:logo].blank?
  end

  def supporter_params
    permitted = params.require(:supporter).permit(:name, :url, :logo, :position, :active)
    permitted.delete(:logo) if permitted[:logo].blank?
    permitted
  end
end
