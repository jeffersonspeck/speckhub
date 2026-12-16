class RadarSubscriptionsController < ApplicationController
  before_action :ensure_personal_area!

  def create
    items = RadarItem.of_institutions_for(current_user).where(id: params[:radar_item_ids])
    items.each { |item| current_user.radar_subscriptions.find_or_create_by!(radar_item: item) }
    return redirect_to(new_radar_item_path, alert: t("radar.flashes.none_selected")) if items.empty?

    redirect_to radar_items_path, notice: t("radar.flashes.subscribed")
  end

  # :id is the radar item.
  def destroy
    current_user.radar_subscriptions.find_by!(radar_item_id: params[:id]).destroy!
    redirect_to radar_items_path, notice: t("radar.flashes.unsubscribed")
  end
end
