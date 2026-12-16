module CommunityHelper
  def community_author_name(record)
    record.author_visible_to?(current_user) ? record.user.name : t("community.anonymous")
  end

  # Photo thumbnail and name of who wrote a discussion or comment. The name opens the
  # author's public profile in a new tab when there is one; anonymous authors stay hidden.
  def community_author(record)
    visible = record.author_visible_to?(current_user)
    user = record.user if visible
    name = community_author_name(record)
    profile = user&.public_journey_profile

    label = if profile && !record.anonymous?
      link_to(name, public_profile_path(profile.slug), target: "_blank", rel: "noopener", class: "community-author-name", data: { author_profile: true })
    else
      tag.span(name, class: "community-author-name")
    end

    tag.span(safe_join([community_avatar(user), label]), class: "community-author")
  end

  def community_avatar(user)
    content = if user.nil?
      tag.i(class: "fas fa-user-secret")
    elsif user.photo?
      image_tag(user.photo.url, alt: "", loading: "lazy")
    else
      user.name.to_s.split.first(2).filter_map(&:first).join.upcase.presence || "U"
    end
    tag.span(content, class: "community-avatar", aria: { hidden: true })
  end

  def moderation_author_name(reportable)
    return reportable.name if reportable.is_a?(User)
    return reportable.user.name if reportable.respond_to?(:user) && reportable.user

    t("moderation.reports.not_applicable")
  end
end
