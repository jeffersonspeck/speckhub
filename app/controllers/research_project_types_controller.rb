class ResearchProjectTypesController < ApplicationController
  include Reorderable

  before_action :authorize_admin!
  before_action :set_research_project_type, only: %i[edit update destroy toggle move_up move_down]

  def index
    @research_project_types = ResearchProjectType.ordered
  end

  def new
    @research_project_type = ResearchProjectType.new(active: true)
  end

  def create
    @research_project_type = ResearchProjectType.new(research_project_type_params)
    if @research_project_type.save
      redirect_to research_project_types_path, notice: t("admin.research_project_types.created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @research_project_type.update(research_project_type_params)
      redirect_to research_project_types_path, notice: t("admin.research_project_types.updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    if @research_project_type.destroy
      redirect_to research_project_types_path, notice: t("admin.research_project_types.destroyed")
    else
      redirect_to research_project_types_path, alert: t("admin.research_project_types.in_use")
    end
  end

  def toggle
    @research_project_type.update!(active: !@research_project_type.active?)
    redirect_to research_project_types_path, notice: t("admin.research_project_types.updated")
  end

  def move_up
    reorder_by(scope: ResearchProjectType.ordered, record: @research_project_type, field: :position, offset: -1)
    redirect_to research_project_types_path, notice: t("app.common.order_updated")
  end

  def move_down
    reorder_by(scope: ResearchProjectType.ordered, record: @research_project_type, field: :position, offset: 1)
    redirect_to research_project_types_path, notice: t("app.common.order_updated")
  end

  private

  def authorize_admin!
    authorize! :manage, ResearchProjectType
  end

  def set_research_project_type
    @research_project_type = ResearchProjectType.find(params[:id])
  end

  def research_project_type_params
    params.require(:research_project_type).permit(:name, :position, :active)
  end
end
