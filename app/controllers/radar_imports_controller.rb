class RadarImportsController < ApplicationController
  before_action :ensure_personal_area!

  def create
    item = RadarImport.new(current_user, RadarItem.shared.find(params[:radar_item_id])).call
    redirect_to radar_items_path, notice: t("radar.public.imported", name: item.full_name)
  end
end
