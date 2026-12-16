class JourneyProfilesController < ApplicationController
  before_action :set_profile
  before_action :set_profile_link_types

  def edit; end

  def update
    if @profile.update(profile_params)
      redirect_to journey_path, notice: t("journey.flashes.profile_updated")
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_profile
    @profile = current_user.journey_profile || current_user.build_journey_profile
  end

  def profile_params
    profile_attributes = params.require(:journey_profile)
    normalize_profile_link_attribute_keys(profile_attributes)
    profile_attributes.permit(
      :slug, :headline, :bio, :research_areas, :public, :show_email, :show_institutions, :show_research, :show_curriculum,
      :show_links,
      profile_links_attributes: %i[id profile_link_type_id label url position _destroy]
    )
  end

  def normalize_profile_link_attribute_keys(profile_attributes)
    link_attributes = profile_attributes[:profile_links_attributes]
    return unless link_attributes.respond_to?(:each_value)

    profile_attributes[:profile_links_attributes] = link_attributes.each_value.with_index.to_h do |attributes, index|
      [index.to_s, attributes]
    end
  end

  def set_profile_link_types
    current_ids = @profile.profile_links.map(&:profile_link_type_id)
    @profile_link_types = ProfileLinkType.where(active: true).or(ProfileLinkType.where(id: current_ids)).ordered
  end
end
