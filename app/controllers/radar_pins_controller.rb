class RadarPinsController < ApplicationController
  def create
    pin = current_user.radar_pins.find_or_initialize_by(company: company)
    raise CanCan::AccessDenied unless pin.visible?

    pin.save!
    redirect_back fallback_location: painel_path, notice: t("radar.pin.added")
  end

  # Also works for an institution the user can no longer reach.
  def destroy
    current_user.radar_pins.find_by(company_id: params[:company_id].presence)&.destroy!
    redirect_back fallback_location: painel_path, notice: t("radar.pin.removed")
  end

  private

  def company
    accessible_companies.find(params[:company_id]) if params[:company_id].present?
  end
end
