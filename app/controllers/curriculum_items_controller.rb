class CurriculumItemsController < ApplicationController
  include Reorderable

  before_action :set_curriculum_item, only: %i[show edit update update_visibility destroy move_up move_down]
  before_action :set_form_options, only: %i[new create edit update]

  def index
    @curriculum_items = filtered_curriculum_items.includes(:curriculum_item_type, :journey_category, :company, :event).prioritized
    @curriculum_item_positions = current_user.curriculum_items.prioritized.pluck(:id).each_with_index.to_h
    @curriculum_item_types = CurriculumItemType.active.ordered
    @journey_categories = current_user.journey_categories.order(:position, :name)
    @eligible_participants = current_user.event_participants
      .where(approved: true)
      .includes(event: %i[company certificates])
      .where.not(id: current_user.curriculum_items.where.not(source_event_participant_id: nil).select(:source_event_participant_id))
      .order(updated_at: :desc)
  end

  def show; end

  def new
    @curriculum_item = current_user.curriculum_items.new
  end

  def create
    @curriculum_item = current_user.curriculum_items.new(curriculum_item_params)
    if @curriculum_item.save
      redirect_to curriculum_items_path, notice: t("journey.flashes.curriculum_created")
    else
      render :new, status: :unprocessable_entity
    end
  end

  def create_from_participant
    participant = current_user.event_participants.where(approved: true).find(params[:participant_id])
    @curriculum_item = CurriculumItem.from_participant(participant, user: current_user)
    @curriculum_item.visibility = :private_record

    if @curriculum_item.save
      redirect_to curriculum_items_path, notice: t("journey.flashes.system_item_added")
    else
      redirect_to curriculum_items_path, alert: @curriculum_item.errors.full_messages.to_sentence
    end
  end

  def edit; end

  def update
    if @curriculum_item.update(curriculum_item_params)
      redirect_to curriculum_items_path, notice: t("journey.flashes.curriculum_updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def update_visibility
    visibility = params.require(:curriculum_item).permit(:visibility)[:visibility]

    if CurriculumItem.visibilities.key?(visibility) && @curriculum_item.update(visibility: visibility)
      redirect_to curriculum_items_path, notice: t("journey.flashes.curriculum_visibility_updated")
    else
      redirect_to curriculum_items_path, alert: t("journey.flashes.curriculum_visibility_invalid")
    end
  end

  def destroy
    @curriculum_item.destroy!
    redirect_to curriculum_items_path, notice: t("journey.flashes.curriculum_removed")
  end

  def move_up
    reorder_by(scope: current_user.curriculum_items.prioritized, record: @curriculum_item, field: :priority, offset: -1, descending: true)
    redirect_to curriculum_items_path, notice: t("app.common.order_updated")
  end

  def move_down
    reorder_by(scope: current_user.curriculum_items.prioritized, record: @curriculum_item, field: :priority, offset: 1, descending: true)
    redirect_to curriculum_items_path, notice: t("app.common.order_updated")
  end

  private

  def filtered_curriculum_items
    items = current_user.curriculum_items

    if params[:q].present?
      pattern = "%#{ActiveRecord::Base.sanitize_sql_like(params[:q])}%"
      items = items.where("curriculum_items.title ILIKE :p OR curriculum_items.issuer ILIKE :p OR curriculum_items.credential_code ILIKE :p", p: pattern)
    end

    items = items.where(curriculum_item_type_id: params[:curriculum_item_type_id]) if params[:curriculum_item_type_id].present?
    items = items.where(journey_category_id: params[:journey_category_id]) if params[:journey_category_id].present?
    items = items.where(visibility: params[:visibility]) if CurriculumItem.visibilities.key?(params[:visibility])

    if params[:date_from].present? && params[:date_to].present?
      items = items.where("curriculum_items.started_on >= ? AND curriculum_items.ended_on <= ?", params[:date_from], params[:date_to])
    elsif params[:date_from].present?
      items = items.where("curriculum_items.started_on >= ?", params[:date_from])
    elsif params[:date_to].present?
      items = items.where("curriculum_items.ended_on <= ?", params[:date_to])
    end

    items
  end

  def set_curriculum_item
    @curriculum_item = current_user.curriculum_items.find(params[:id])
  end

  def set_form_options
    @curriculum_item_types = CurriculumItemType.active
      .or(CurriculumItemType.where(id: @curriculum_item&.curriculum_item_type_id))
      .ordered
  end

  def curriculum_item_params
    params.require(:curriculum_item).permit(
      :title, :issuer, :description, :curriculum_item_type_id, :visibility, :started_on, :ended_on,
      :credential_code, :credential_url, :journey_category_id, :company_id, :document,
      :document_public, :document_note,
      curriculum_item_members_attributes: %i[id user_id name company_id role position _destroy]
    )
  end
end
