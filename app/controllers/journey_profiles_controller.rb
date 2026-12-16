class JourneyProfilesController < ApplicationController
  before_action :set_profile
  before_action :set_profile_link_types

  def edit
    build_links_found_in_bio
  end

  def update
    attributes = profile_params
    attributes[:bio] = bio_without_moved_links(attributes)
    if @profile.update(attributes)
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
      profile_links_attributes: %i[id profile_link_type_id label url position _destroy from_bio]
    )
  end

  def normalize_profile_link_attribute_keys(profile_attributes)
    link_attributes = profile_attributes[:profile_links_attributes]
    return unless link_attributes.respond_to?(:each_value)

    profile_attributes[:profile_links_attributes] = link_attributes.each_value.with_index.to_h do |attributes, index|
      [index.to_s, attributes]
    end
  end

  # Links written in the bio show on the public profile but were not in the list, so they could not be
  # removed. They now appear as rows of the list, marked as found in the bio.
  def build_links_found_in_bio
    position = @profile.profile_links.map(&:position).compact.max.to_i
    PublicProfiles::ExternalLinks.unsaved_bio_links(@profile.profile_links, @profile.bio).each do |url, known|
      type = ProfileLinkType.find_by(code: known[:code], active: true)
      next unless type

      position += 1
      @profile.profile_links.build(profile_link_type: type, url: url, position: position, from_bio: url)
    end
  end

  # Whether the person kept or removed a link found in the bio, its address leaves the bio: from now on
  # it is managed only in the list.
  def bio_without_moved_links(attributes)
    bio = attributes.key?(:bio) ? attributes[:bio] : @profile.bio
    moved = Array(attributes[:profile_links_attributes]&.values).filter_map { |link| link[:from_bio].presence }
    return bio if moved.empty? || bio.blank?

    fragment = Nokogiri::HTML::DocumentFragment.parse(bio.to_s)
    fragment.css("a").each { |link| link.remove if moved.include?(link["href"].to_s.strip) || moved.include?(link.text.strip) }
    label = /(curr[ií]culo\s+)?(lattes|orcid|google\s+scholar|google\s+acad[eê]mico)\s*:\s*[.,;]?/i
    fragment.xpath(".//text()").each do |node|
      text = moved.reduce(node.text) { |value, url| value.gsub(url, "") }
      next if text == node.text

      text = text.gsub(label, "").gsub(/[ \t]{2,}/, " ").gsub(/ *\n */, "\n").gsub(/\n{2,}/, "\n").gsub(/\A\s*[.,;]\s*/, "")
      node.content = text
    end
    fragment.css("p, div").each { |block| block.remove if block.text.gsub(/[[:space:]]/, "").empty? }
    fragment.to_html.strip
  end

  def set_profile_link_types
    current_ids = @profile.profile_links.map(&:profile_link_type_id)
    @profile_link_types = ProfileLinkType.where(active: true).or(ProfileLinkType.where(id: current_ids)).ordered
  end
end
