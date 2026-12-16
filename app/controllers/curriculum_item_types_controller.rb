class CurriculumItemTypesController < ApplicationController
  include Reorderable

  before_action :authorize_admin!
  before_action :set_curriculum_item_type, only: %i[edit update destroy toggle move_up move_down]

  def index
    @curriculum_item_types = CurriculumItemType.ordered
  end

  def new
    @curriculum_item_type = CurriculumItemType.new(active: true)
  end

  def create
    @curriculum_item_type = CurriculumItemType.new(curriculum_item_type_params)
    if @curriculum_item_type.save
      redirect_to curriculum_item_types_path, notice: t("admin.curriculum_item_types.created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @curriculum_item_type.update(curriculum_item_type_params)
      redirect_to curriculum_item_types_path, notice: t("admin.curriculum_item_types.updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @curriculum_item_type.destroy
      redirect_to curriculum_item_types_path, notice: t("admin.curriculum_item_types.destroyed")
    else
      redirect_to curriculum_item_types_path, alert: t("admin.curriculum_item_types.in_use")
    end
  end

  def toggle
    @curriculum_item_type.update!(active: !@curriculum_item_type.active?)
    redirect_to curriculum_item_types_path, notice: t("admin.curriculum_item_types.updated")
  end

  def move_up
    reorder_by(scope: CurriculumItemType.ordered, record: @curriculum_item_type, field: :position, offset: -1)
    redirect_to curriculum_item_types_path, notice: t("app.common.order_updated")
  end

  def move_down
    reorder_by(scope: CurriculumItemType.ordered, record: @curriculum_item_type, field: :position, offset: 1)
    redirect_to curriculum_item_types_path, notice: t("app.common.order_updated")
  end

  private

  def authorize_admin!
    authorize! :manage, CurriculumItemType
  end

  def set_curriculum_item_type
    @curriculum_item_type = CurriculumItemType.find(params[:id])
  end

  def curriculum_item_type_params
    params.require(:curriculum_item_type).permit(:name, :position, :active)
  end
end
