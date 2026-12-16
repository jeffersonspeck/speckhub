module ApplicationHelper
  EDUCATIONAL_MANAGEMENT_CONTROLLERS = %w[
    companies company_users company_roles company_relationships events
    event_participants certificate_templates certificate_elements links
    company_radar_items
  ].freeze

  NOTIFICATION_ICONS = {
    "research_project_update" => "fa-flask",
    "research_project_update_comment" => "fa-comment-medical",
    "discussion_comment" => "fa-comments",
    "followed_research_update" => "fa-user-check",
    "direct_message" => "fa-paper-plane"
  }.freeze

  def notification_icon(kind)
    NOTIFICATION_ICONS.fetch(kind, "fa-bell")
  end

  def home_path
    return painel_path if user_signed_in?
    return unauthenticated_root_path unless Rails.env.production?

    request.subdomain.gsub(/^www\./, "") == "hub" ? hub_root_path : default_root_path
  end

  def educational_management_screen?
    return false unless EDUCATIONAL_MANAGEMENT_CONTROLLERS.include?(controller_name)
    return false if controller_name == "events" && %w[events_public event_details].include?(action_name)

    true
  end

  def resolved_favorite_navigation_items(selected_company)
    current_user.navigation_favorites.order(:created_at).filter_map do |favorite|
      item = NavigationItem.find(favorite.key)
      next if item.nil?
      next if item.requires_company && selected_company.nil?

      path = item.company_arg ? public_send(item.path_method, selected_company) : public_send(item.path_method)
      { item: item, path: path }
    rescue StandardError
      nil
    end
  end

  def educational_management_title
    key = case controller_name
    when "companies" then "institutions"
    when "company_users"
      return t("membership_workspace.institution_requests_title") if action_name == "mine"

      "institutional_links"
    when "company_roles" then "institution_roles"
    when "company_relationships" then "institution_structure"
    when "events" then "events"
    when "event_participants" then "registrations"
    when "certificate_templates" then "certificate_templates"
    when "certificate_elements" then "elements"
    when "links" then "links_qr"
    when "company_radar_items" then "company_radar"
    else
      "educational_management"
    end

    t("app.navigation.#{key}")
  end

  def company_selector_return_path
    return educational_management_index_path if %w[show edit].include?(action_name)

    path = request.fullpath
    if params[:company_id].present? && %w[events links company_radar_items].include?(controller_name)
      path.sub(%r{\A/companies/\d+/(?=events|links|radar)}, "/companies/__company_id__/")
    else
      path
    end
  end

  def educational_management_index_path
    case controller_name
    when "companies" then companies_path
    when "company_users" then company_users_path
    when "company_roles" then company_roles_path
    when "company_relationships" then company_relationships_path
    when "events" then "/companies/__company_id__/events"
    when "event_participants" then event_participants_path
    when "certificate_templates" then certificate_templates_path
    when "certificate_elements" then certificate_elements_path
    when "links" then "/companies/__company_id__/links"
    when "company_radar_items" then "/companies/__company_id__/radar"
    else
      painel_path
    end
  end

  RICH_TEXT_TAGS = %w[
    p br strong b em i u s h1 h2 h3 h4 h5 h6 blockquote ul ol li a img iframe
    table thead tbody tfoot tr th td code pre span div
  ].freeze
  RICH_TEXT_ATTRIBUTES = %w[
    href target rel style class src alt width height
    frameborder allow allowfullscreen referrerpolicy title
  ].freeze
  SAFE_VIDEO_EMBED_SRC = %r{\Ahttps://(www\.)?(youtube(-nocookie)?\.com/embed/|player\.vimeo\.com/video/)}.freeze

  SPECK_PERSONAL_PAGES = %w[speck about download].freeze

  # The "create your account" bubble shows to visitors on every Hub page, but not on the
  # sign-in and sign-up screens nor on the personal Speck Applications pages.
  def signup_bubble?
    return false if user_signed_in? || devise_controller?

    !(controller_name == "static_pages" && action_name.in?(SPECK_PERSONAL_PAGES))
  end

  def rich_text_content(content)
    html = sanitize(content.to_s, tags: RICH_TEXT_TAGS, attributes: RICH_TEXT_ATTRIBUTES)
    fragment = Nokogiri::HTML::DocumentFragment.parse(html)
    fragment.css("iframe").each { |node| node.remove unless node["src"].to_s.match?(SAFE_VIDEO_EMBED_SRC) }
    fragment.to_html.html_safe
  end

  def rich_text_excerpt(content, length: 180)
    strip_tags(content.to_s).squish.truncate(length)
  end

  IMAGE_EXTENSIONS = %w[png jpg jpeg gif webp bmp svg].freeze

  def attachment_viewer_kind(content_type, filename)
    content_type = content_type.to_s
    return "pdf" if content_type == "application/pdf"
    return "image" if content_type.start_with?("image/")

    extension = File.extname(filename.to_s).delete(".").downcase
    return "pdf" if extension == "pdf"
    return "image" if IMAGE_EXTENSIONS.include?(extension)

    nil
  end

  def alert_class_for(flash_type)
    case flash_type.to_sym
    when :notice
      'alert-success'    # Procedimento correto
    when :alert, :error
      'alert-danger'     # Erro
    when :warning
      'alert-warning'    # Aviso
    else
      'alert-info'       # Informação geral
    end
  end

  def markdown(text)
    renderer = Redcarpet::Render::HTML.new
    markdown = Redcarpet::Markdown.new(renderer, extensions = {})
    markdown.render(text).html_safe
  end

  # Pode finalizar se:
  #  - o evento já está publicado
  #  - a data final já passou
  def can_be_finished?(event)
    event.published? && event.end_date.to_date <= Date.current
  end

  # Pode publicar se:
  #  - o evento ainda NÃO está finalizado
  #  - a data inicial é hoje ou ainda não chegou
  def can_be_published?(event)
    !event.finished? # && event.start_date.to_date >= Date.current
  end

  def can_be_certificate?(event)
    if event.event_participants.exists? && event.finished
      true
    else
      false
    end
  end
end
