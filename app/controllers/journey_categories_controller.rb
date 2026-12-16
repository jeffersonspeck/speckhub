class JourneyCategoriesController < ApplicationController
  before_action :set_category, only: %i[edit update destroy move_up move_down]

  def index
    @categories = ordered_categories
    @category = current_user.journey_categories.new
  end

  def create
    @category = current_user.journey_categories.new(category_params)
    @category.position = current_user.journey_categories.maximum(:position).to_i + 1

    if @category.save
      redirect_to journey_categories_path, notice: t("journey.flashes.category_created")
    else
      @categories = ordered_categories
      render :index, status: :unprocessable_entity
    end
  end

  def edit; end

  def update
    if @category.update(category_params)
      redirect_to journey_categories_path, notice: t("journey.flashes.category_updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def move_up
    move_category_by(-1)
  end

  def move_down
    move_category_by(1)
  end

  def destroy
    @category.destroy!
    redirect_to journey_categories_path, notice: t("journey.flashes.category_removed")
  end

  private

  def set_category
    @category = current_user.journey_categories.find(params[:id])
  end

  def ordered_categories
    current_user.journey_categories.reorder(:position, :name, :id)
  end

  def move_category_by(offset)
    categories = ordered_categories.to_a
    current_index = categories.index(@category)
    target_index = current_index + offset

    if target_index.between?(0, categories.length - 1)
      categories[current_index], categories[target_index] = categories[target_index], categories[current_index]

      JourneyCategory.transaction do
        categories.each_with_index { |category, index| category.update_column(:position, index) }
      end
    end

    redirect_to journey_categories_path, notice: t("journey.flashes.category_order_updated")
  end

  def category_params
    params.require(:journey_category).permit(:name, :color)
  end
end
