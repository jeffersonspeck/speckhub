class FollowsController < ApplicationController
  def create
    followable = find_followable
    current_user.follows.find_or_create_by!(followable: followable)
    redirect_back fallback_location: discover_path, notice: t("journey.flashes.followed")
  end

  def destroy
    current_user.follows.find(params[:id]).destroy!
    redirect_back fallback_location: timeline_path, notice: t("journey.flashes.unfollowed")
  end

  private

  def find_followable
    type = params.require(:followable_type)
    raise ActiveRecord::RecordNotFound unless Follow::FOLLOWABLE_TYPES.include?(type)

    id = params.require(:followable_id)
    case type
    when "User"
      User.joins(:journey_profile).where(journey_profiles: { public: true }).find(id)
    when "Company"
      Company.active.find(id)
    end
  end
end
